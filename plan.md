**Git for Cooking** (podríamos llamarlo *Fork & Knife*, *CommitCook* o *GastroGit*) no es un recetario más: es un **sistema de control de versiones distribuido para la gastronomía**.

El problema de las webs de recetas actuales es que son estáticas y lineales. En la cocina real, tú partes de una receta base (ej. una Carbonara tradicional) y vas iterando: *«en el intento 2 subí la proporción de Grana Padano al 40% y usé solo yemas»*, o alguien hace un *fork* para adaptarla a otro ingrediente y luego quieres comparar exactamente qué cambió respecto a la original.

Aquí tienes el diseño de ingeniería completo pensado para lucir **Java 21+, Spring Boot 3, Arquitectura Hexagonal y PostgreSQL avanzado**.

---

## 1. Mapeo del Dominio (De Git a la Cocina)

En lugar de versionar archivos de texto línea por línea, versionamos **Grafos de Recetas Estructurados**:

| Concepto Git | Equivalente en *Git for Cooking* | Comportamiento Técnico |
| --- | --- | --- |
| **Repository** | **Receta Base (Plato)** | El contenedor lógico del plato (ej. `oscar/carbonara-clasica`). |
| **Commit** | **Iteración Inmutable** | Una foto exacta e inmutable de la receta en un momento dado (ingredientes exactos, pasos, tiempos, temperaturas). Identificada por un hash SHA-256 de su contenido. |
| **Branch** | **Variante Experimental** | Líneas de evolución dentro de tu propia cocina (ej. `main` para tu receta consolidada, `exp/mas-pimienta` o `exp/sin-lactosa`). |
| **Fork** | **Adaptación de otro Chef** | Clonar el árbol de commits de otro usuario a tu espacio para evolucionarlo a tu gusto manteniendo la atribución al autor original. |
| **Diff** | **Comparador Culinario** | Algoritmo que compara dos *commits* cualesquiera y muestra deltas semánticos: `+15g Guanciale`, `-1 Huevo entero`, `+2 Yemas`, `Paso 3: 180°C -> 200°C`. |
| **Pull Request** | **Propuesta de Mejora** | Un usuario que hizo un *fork* descubre una mejora brutal en la emulsión y le propone al autor original fusionar (*merge*) ese cambio en su receta principal. |
| **Execution Log** | **Cook Run (CI/CD)** | Un registro de "ejecución en cocina" asociado a un *commit* concreto: fotos del resultado, notas de cata y valoración (¿salió seca?, ¿quedó perfecta?). |
| **Cookbook** | **Not a gh concept** | Agrupación de recetas (repositorios). |
---

## 2. Arquitectura del Sistema y Modelo de Dominio (DDD)

Para aplicar **Arquitectura Hexagonal** pura, el núcleo de dominio (`domain`) no debe tener ni una sola anotación de Spring ni de JPA/Hibernate. Todo el cálculo de árboles, hashes y *diffs* ocurre en memoria con objetos Java puros (usando `records` e inmutabilidad).

### Inmutabilidad y *Content-Addressable Storage* (Merkle DAG)

Al igual que Git por dentro, un `RecipeCommit` debe ser **100% inmutable**.

* Si cambias `100g de Guanciale` por `120g de Guanciale`, no haces un `UPDATE` en la base de datos: generas un nuevo `RecipeCommit` cuyo `parent_id` apunta al commit anterior.
* El ID o hash del commit se puede calcular haciendo un SHA-256 canónico del JSON de los ingredientes + pasos + `parent_hash`. Así garantizas integridad criptográfica sin tocar librerías externas.

```java
// Ejemplo en la capa de Dominio Puro (Java 21 Records)
public record RecipeSnapshot(
    Map<IngredientId, Quantity> ingredients, // Ej: GUANCIALE -> 150g
    List<CookingStep> steps,                 // Ordenados secuencialmente
    CookingMetadata metadata                 // Tiempo prep, dificultad, raciones base
) {}

public record RecipeDiff(
    List<IngredientDelta> ingredientChanges, // ADDED, REMOVED, QUANTITY_CHANGED
    List<StepDelta> stepChanges              // MODIFIED, REORDERED, ADDED
) {}

```

---

## 3. Diseño de Base de Datos en PostgreSQL (El Reto de Persistencia)

El gran reto en SQL es consultar árboles genealógicos de recetas (*"dame todo el historial de commits desde esta rama hasta el origen"* o *"encuentra el ancestro común más cercano —LCA— entre estas dos recetas para calcular el Diff"*) sin hacer 50 queries recursivas desde Java.

Combinaremos **tres características estrella de PostgreSQL**:

1. **Extensión `ltree**` para materializar la ruta del árbol y hacer consultas de descendientes/ancestros en sub-milisegundos usando índices GiST.
2. **Consultas Recursivas (`WITH RECURSIVE`)** para recorrer el DAG (Grafo Acíclico Dirigido) cuando hay *merges*.
3. **`JSONB` con índices GIN** para almacenar el *snapshot* del commit y permitir búsquedas ultrarrápidas como *"recetas que en algún commit usen Grana Padano y se cocinen en menos de 20 minutos"*.

### Esquema DDL Propuesto

```sql
CREATE EXTENSION IF NOT EXISTS ltree;

-- 1. El Repositorio de la Receta
CREATE TABLE repositories (
    id UUID PRIMARY KEY,
    owner_id UUID NOT NULL,
    name VARCHAR(120) NOT NULL,
    forked_from_repo_id UUID REFERENCES repositories(id),
    default_branch_id UUID,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(owner_id, name)
);

-- 2. Commits Inmutables (El corazón del DAG)
CREATE TABLE commits (
    id UUID PRIMARY KEY,
    repo_id UUID NOT NULL REFERENCES repositories(id),
    author_id UUID NOT NULL,
    parent_id UUID REFERENCES commits(id),
    merge_parent_id UUID REFERENCES commits(id), -- Solo relleno si es un Merge Commit
    commit_hash CHAR(64) NOT NULL,               -- SHA-256 del snapshot + padres
    message VARCHAR(500) NOT NULL,               -- Ej: "Subo temperatura del horno para dorar mejor"
    tree_path ltree NOT NULL,                    -- Ruta materializada ej: 'root.c1.c2.c5'
    snapshot JSONB NOT NULL,                     -- Ingredientes normalizados y pasos
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Índices de alto rendimiento
CREATE INDEX idx_commits_tree_path ON commits USING GIST (tree_path);
CREATE INDEX idx_commits_snapshot_gin ON commits USING GIN (snapshot jsonb_path_ops);

-- 3. Ramas (Punteros móviles a un Commit)
CREATE TABLE branches (
    id UUID PRIMARY KEY,
    repo_id UUID NOT NULL REFERENCES repositories(id),
    name VARCHAR(50) NOT NULL,                   -- Ej: 'main', 'exp-guanciale-crujiente'
    head_commit_id UUID NOT NULL REFERENCES commits(id),
    UNIQUE(repo_id, name)
);

```

---

## 4. Los 4 Grandes Retos Técnicos a Resolver en el Backend

### Reto A: El Motor de *Diffing* Semántico y *Three-Way Merge*

En código fuente, Git compara líneas de texto (algoritmo de Myers). En cocina, comparar texto plano es inútil. Tienes que programar tu propio **motor de comparación semántica en el dominio**:

* **Ingredientes:** Si la rama A tiene `100g Guanciale` y la rama B tiene `150g Guanciale`, el diff debe estructurarse como `Delta(+50%, +50g)`. Además, debes normalizar unidades en el dominio (si alguien pone `0.15 kg`, el motor debe saber que equivale a `150 g`).
* **Pasos de cocción:** Emparejar pasos aunque hayan cambiado de orden usando distancia de edición (Levenshtein/Jaro-Winkler) o identificadores estables por paso, detectando cambios específicos en parámetros clave (tiempo en segundos y temperatura en grados).
* **Three-Way Merge:** Si tú creas una rama experimental para cambiar el tiempo de cocción de la pasta y en la rama `main` ajustas la cantidad de pimienta, al hacer *merge* el sistema debe buscar el **Ancestro Común Más Cercano (LCA)** en el grafo de commits, aplicar ambos deltas automáticamente sin conflicto y detectar un **Conflicto de Merge** real solo si ambas ramas modificaron el mismo ingrediente o el mismo paso con valores distintos.

### Reto B: Escalado No Lineal y Porcentajes de Panadero

Para que la app sea una herramienta de precisión para amantes de la cocina, los ingredientes dentro del `snapshot` no solo se guardan en gramos absolutos, sino también referenciados a un **ingrediente ancla** (igual que el *porcentaje de panadero*, donde la harina es el 100%, o en un plato de pasta, donde la pasta seca es el 100%).

* Esto permite que cuando un usuario visualiza un commit y pide escalarlo de 2 a 6 personas, o dice *"solo tengo 230g de pasta en la despensa, ajústame el resto de la receta al miligramo"*, el backend recalcula todas las proporciones al vuelo manteniendo la relación termodinámica y de emulsión intacta.

### Reto C: Concurrencia al mover punteros de Ramas (*Optimistic Locking*)

Si dos colaboradores de un mismo recetario intentan hacer *commit* sobre la rama `main` al mismo tiempo, ocurriría el clásico problema de *Lost Update* (igual que un `git push` rechazado porque tu rama local no está actualizada).

* Puedes resolverlo en PostgreSQL mediante **Compare-And-Swap (CAS)** atómico:
```sql
UPDATE branches 
SET head_commit_id = :newCommitId 
WHERE id = :branchId AND head_commit_id = :expectedPreviousCommitId;

```


* Si el `UPDATE` devuelve `0 rows affected`, lanzas una excepción de dominio `NonFastForwardException`, obligando al usuario a hacer un *merge* previo.

### Reto D: Árbol de Popularidad y *Trending Forks* (Read Model / CQRS)

Calcular en vivo qué receta tiene más *forks*, cuántos *Cook Runs* exitosos acumula toda su familia de ramas y qué variante de un plato es la mejor valorada por la comunidad puede penalizar la base de datos si se hace con `JOINs` al vuelo.

* Puedes implementar un patrón **CQRS ligero**: cada vez que alguien hace un *commit*, un *fork* o registra un *Cook Run*, publicas un evento de dominio interno (usando `ApplicationEventPublisher` de Spring o una tabla `outbox`) que actualiza de forma asíncrona una vista materializada en PostgreSQL o una proyección optimizada para lectura.

---

## 5. Hoja de Ruta Sugerida (MVP en 4 Fases)

1. **Fase 1 — El Core Git en Memoria (Dominio Puro):**
Construye el modelo de dominio en Java 21 (`RecipeRepository`, `Commit`, `Branch`, `RecipeSnapshot`) y los algoritmos de `Diff` y `ThreeWayMerge` cubiertos al 100% con tests unitarios (JUnit 5 + AssertJ), sin tocar aún base de datos ni Spring.
2. **Fase 2 — Persistencia del Grafo y API REST:**
Conecta la capa de infraestructura con Spring Boot 3 y PostgreSQL (`ltree` + `JSONB`). Expón los endpoints para crear repositorios, hacer commits, crear ramas, hacer forks y pedir el diff entre dos commits cualesquiera.
3. **Fase 3 — El Visor de Grafo y Comparador Visual (Frontend):**
Crea una interfaz limpia donde se vea a la izquierda el grafo de ramas/commits (como el árbol de GitKraken o GitHub Network Graph) y a la derecha el comparador lado a lado (*side-by-side diff*) resaltando en verde los ingredientes/tiempos añadidos y en rojo los reducidos.
4. **Fase 4 — *Cook Runs* y Escalador Inteligente:**
Añade el modo "Ejecución en Cocina" (un *checklist* interactivo con temporizadores extraídos del commit actual donde al terminar subes foto y nota de cata vinculada a ese hash exacto).

## Responsabilidades del agente.

1. Generar un plan más extenso a partir de este (en inglés) que divida el desarrollo en fases. En primer lugar el backend de un MVP reducido y en segundo lugar el frontend de dicho MVP para tener una referencia, pero evalúa tu las fases.
2. La idea es que el frontend sea multiplataforma (ios, android, web). Ten en cuenta a lo largo del desarrollo que será necesario pasar las validaciones de las tiendas de aplicaciones.
3. Es importante realizar un frontend moderno, robusto y con identidad desde el inicio del desarrollo incluso el mvp ya que el desarrollador es backend y no tocará el front ni sabrá guiarte. Desde el MVP, mantén en el backend una arquitectura hexagonal escalable con buenas prácticas.
4. Para el back la tecnología usada deberá ser java.
5. Incluye en el plan que para la implementación de las tareas es importante que el agente solicite validación al usuario a la hora sobre todo de validar los modelos de dominio de los componentes del sistema y su comportamiento. La idea es ir construyendo feature a feature los elementos (recetas, commits...).
6. Ten en cuenta que el plan va a ser una guía para el proyecto en general, no necesitas entrar en detalles de clases por poner un ejemplo.
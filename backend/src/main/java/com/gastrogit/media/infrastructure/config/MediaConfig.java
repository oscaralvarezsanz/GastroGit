package com.gastrogit.media.infrastructure.config;

import com.gastrogit.media.application.port.out.MediaStoragePort;
import com.gastrogit.media.infrastructure.out.storage.NoOpMediaStorageAdapter;
import com.gastrogit.media.infrastructure.out.storage.S3CompatibleMediaStorageAdapter;
import java.net.URI;
import java.time.Clock;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;
import software.amazon.awssdk.auth.credentials.AwsBasicCredentials;
import software.amazon.awssdk.auth.credentials.StaticCredentialsProvider;
import software.amazon.awssdk.core.checksums.RequestChecksumCalculation;
import software.amazon.awssdk.core.checksums.ResponseChecksumValidation;
import software.amazon.awssdk.http.urlconnection.UrlConnectionHttpClient;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.S3ClientBuilder;
import software.amazon.awssdk.services.s3.S3Configuration;
import software.amazon.awssdk.services.s3.model.CreateBucketRequest;
import software.amazon.awssdk.services.s3.model.HeadBucketRequest;
import software.amazon.awssdk.services.s3.model.NoSuchBucketException;
import software.amazon.awssdk.services.s3.model.S3Exception;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;

@Configuration
@EnableConfigurationProperties(MediaProperties.class)
public class MediaConfig {

    private static final Logger log = LoggerFactory.getLogger(MediaConfig.class);

    @Configuration
    @EnableScheduling
    @ConditionalOnProperty(name = "gastrogit.media.cleanup.enabled", havingValue = "true", matchIfMissing = true)
    static class MediaSchedulingConfig {}

    @Bean
    @ConditionalOnProperty(name = "gastrogit.media.enabled", havingValue = "false", matchIfMissing = true)
    public MediaStoragePort noOpMediaStoragePort() {
        return new NoOpMediaStorageAdapter();
    }

    @Bean(destroyMethod = "close")
    @ConditionalOnProperty(name = "gastrogit.media.enabled", havingValue = "true")
    public S3Client mediaS3Client(MediaProperties properties) {
        MediaProperties.S3Properties s3 = properties.s3();
        validateRequiredS3Settings(s3);

        StaticCredentialsProvider credentialsProvider =
                StaticCredentialsProvider.create(AwsBasicCredentials.create(s3.accessKey(), s3.secretKey()));
        S3Configuration serviceConfig = S3Configuration.builder()
                .pathStyleAccessEnabled(Boolean.TRUE.equals(s3.pathStyle()))
                .chunkedEncodingEnabled(false)
                .build();

        S3ClientBuilder builder = S3Client.builder()
                .httpClient(UrlConnectionHttpClient.create())
                .region(Region.of(s3.region()))
                .credentialsProvider(credentialsProvider)
                .requestChecksumCalculation(RequestChecksumCalculation.WHEN_REQUIRED)
                .responseChecksumValidation(ResponseChecksumValidation.WHEN_REQUIRED)
                .serviceConfiguration(serviceConfig);

        if (s3.endpoint() != null && !s3.endpoint().isBlank()) {
            builder.endpointOverride(URI.create(s3.endpoint()));
        }

        S3Client client = builder.build();
        if (Boolean.TRUE.equals(s3.autoCreateBucket())) {
            ensureBucketExists(client, s3.bucket());
        }
        return client;
    }

    @Bean(destroyMethod = "close")
    @ConditionalOnProperty(name = "gastrogit.media.enabled", havingValue = "true")
    public S3Presigner mediaS3Presigner(MediaProperties properties) {
        MediaProperties.S3Properties s3 = properties.s3();
        validateRequiredS3Settings(s3);

        StaticCredentialsProvider credentialsProvider =
                StaticCredentialsProvider.create(AwsBasicCredentials.create(s3.accessKey(), s3.secretKey()));
        S3Configuration serviceConfig = S3Configuration.builder()
                .pathStyleAccessEnabled(Boolean.TRUE.equals(s3.pathStyle()))
                .checksumValidationEnabled(false)
                .chunkedEncodingEnabled(false)
                .build();

        S3Presigner.Builder builder = S3Presigner.builder()
                .region(Region.of(s3.region()))
                .credentialsProvider(credentialsProvider)
                .serviceConfiguration(serviceConfig);

        if (s3.endpoint() != null && !s3.endpoint().isBlank()) {
            builder.endpointOverride(URI.create(s3.endpoint()));
        }

        return builder.build();
    }

    @Bean
    @ConditionalOnProperty(name = "gastrogit.media.enabled", havingValue = "true")
    public MediaStoragePort s3MediaStoragePort(
            S3Client mediaS3Client, S3Presigner mediaS3Presigner, MediaProperties properties) {
        return new S3CompatibleMediaStorageAdapter(
                mediaS3Client, mediaS3Presigner, properties.s3().bucket(), Clock.systemUTC());
    }

    private static void validateRequiredS3Settings(MediaProperties.S3Properties s3) {
        if (s3.bucket() == null || s3.bucket().isBlank()) {
            throw new IllegalStateException("gastrogit.media.s3.bucket must be set when media is enabled");
        }
        if (s3.accessKey() == null || s3.accessKey().isBlank()) {
            throw new IllegalStateException("gastrogit.media.s3.access-key must be set when media is enabled");
        }
        if (s3.secretKey() == null || s3.secretKey().isBlank()) {
            throw new IllegalStateException("gastrogit.media.s3.secret-key must be set when media is enabled");
        }
    }

    private static void ensureBucketExists(S3Client client, String bucket) {
        try {
            client.headBucket(HeadBucketRequest.builder().bucket(bucket).build());
        } catch (NoSuchBucketException ex) {
            createBucket(client, bucket);
        } catch (S3Exception ex) {
            if (ex.statusCode() == 404) {
                createBucket(client, bucket);
            } else {
                throw ex;
            }
        }
    }

    private static void createBucket(S3Client client, String bucket) {
        log.info("Creating media bucket {}", bucket);
        client.createBucket(CreateBucketRequest.builder().bucket(bucket).build());
    }
}

package com.institute.backend.config;

import com.google.auth.oauth2.GoogleCredentials;
import com.google.firebase.FirebaseApp;
import com.google.firebase.FirebaseOptions;
import org.springframework.context.annotation.Configuration;

import jakarta.annotation.PostConstruct;
import java.io.FileInputStream;
import java.io.IOException;

@Configuration
public class FirebaseConfig {

    @PostConstruct
    public void initialize() {
        try {
            // NOTE: Add your firebase-adminsdk.json file to the root of the java-backend directory.
            // You can download it from Firebase Console -> Project Settings -> Service Accounts -> Generate New Private Key
            FileInputStream serviceAccount =
                    new FileInputStream("firebase-adminsdk.json");

            FirebaseOptions options = FirebaseOptions.builder()
                    .setCredentials(GoogleCredentials.fromStream(serviceAccount))
                    .build();

            if (FirebaseApp.getApps().isEmpty()) {
                FirebaseApp.initializeApp(options);
                System.out.println("Firebase Admin SDK initialized");
            }
        } catch (IOException e) {
            System.err.println("Error initializing Firebase Admin SDK. Check if firebase-adminsdk.json exists.");
            e.printStackTrace();
        }
    }
}

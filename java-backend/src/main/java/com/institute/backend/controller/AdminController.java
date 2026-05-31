package com.institute.backend.controller;

import com.google.cloud.firestore.Firestore;
import com.google.firebase.auth.FirebaseAuth;
import com.google.firebase.auth.UserRecord;
import com.google.firebase.cloud.FirestoreClient;
import com.institute.backend.dto.CreateUserRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/admin/users")
public class AdminController {

    @PostMapping("/create")
    public ResponseEntity<String> createUser(@RequestBody CreateUserRequest request) {
        try {
            // 1. Create user in Firebase Auth
            UserRecord.CreateRequest authRequest = new UserRecord.CreateRequest()
                    .setEmail(request.getEmail())
                    .setPassword(request.getPassword())
                    .setDisplayName(request.getName());
                    
            UserRecord userRecord = FirebaseAuth.getInstance().createUser(authRequest);
            String uid = userRecord.getUid();

            // 2. Save user details in Firestore
            Firestore db = FirestoreClient.getFirestore();
            Map<String, Object> userData = new HashMap<>();
            userData.put("name", request.getName());
            userData.put("email", request.getEmail());
            userData.put("role", request.getRole());
            userData.put("isActive", true);
            userData.put("createdAt", System.currentTimeMillis());

            db.collection("users").document(uid).set(userData);

            return ResponseEntity.ok("User created successfully with UID: " + uid);
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body("Error creating user: " + e.getMessage());
        }
    }

    @PutMapping("/{uid}/status")
    public ResponseEntity<String> updateUserStatus(@PathVariable String uid, @RequestParam boolean active) {
        try {
            // Update auth status to disable/enable user login
            UserRecord.UpdateRequest request = new UserRecord.UpdateRequest(uid)
                    .setDisabled(!active);
            FirebaseAuth.getInstance().updateUser(request);

            // Update user document in Firestore
            Firestore db = FirestoreClient.getFirestore();
            Map<String, Object> updates = new HashMap<>();
            updates.put("isActive", active);
            
            db.collection("users").document(uid).update(updates);
            
            return ResponseEntity.ok("User status updated successfully");
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body("Error updating user status: " + e.getMessage());
        }
    }

    @DeleteMapping("/{uid}")
    public ResponseEntity<String> deleteUser(@PathVariable String uid) {
        try {
            // Delete from Firebase Auth
            FirebaseAuth.getInstance().deleteUser(uid);
            
            // Delete from Firestore
            Firestore db = FirestoreClient.getFirestore();
            db.collection("users").document(uid).delete();
            
            return ResponseEntity.ok("User deleted successfully");
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body("Error deleting user: " + e.getMessage());
        }
    }
}

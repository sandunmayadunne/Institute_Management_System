package com.institute.backend.controller;

import com.google.cloud.firestore.Firestore;
import com.google.firebase.cloud.FirestoreClient;
import com.institute.backend.dto.AttendanceRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/attendance")
public class AttendanceController {

    @PostMapping("/mark")
    public ResponseEntity<String> markAttendance(@RequestBody AttendanceRequest request) {
        try {
            Firestore db = FirestoreClient.getFirestore();
            
            // Generate a unique ID for the attendance record
            String recordId = UUID.randomUUID().toString();
            
            Map<String, Object> data = new HashMap<>();
            data.put("userId", request.getUserId());
            data.put("latitude", request.getLatitude());
            data.put("longitude", request.getLongitude());
            data.put("timestamp", request.getTimestamp());
            
            // Save to 'attendance' collection
            db.collection("attendance").document(recordId).set(data);
            
            return ResponseEntity.ok("Attendance marked successfully");
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.status(500).body("Error marking attendance: " + e.getMessage());
        }
    }
}

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jaega_admin/admin_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyCwFJ34onS-iy_rDtchbGtag3sE_ywqY8U",
      authDomain: "maria-jaega.firebaseapp.com",
      projectId: "maria-jaega",
      storageBucket: "maria-jaega.firebasestorage.app",
      messagingSenderId: "818254636026",
      appId: "1:818254636026:web:439c894f9919857cad7a43",
      measurementId: "G-R5F9EXQ986",
    ),
  );
  runApp(const AdminApp());
}

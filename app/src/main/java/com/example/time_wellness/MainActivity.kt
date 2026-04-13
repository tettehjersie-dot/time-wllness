package com.example.time_wellness

import android.os.Bundle
import android.view.LayoutInflater
import android.widget.Toast
import androidx.appcompat.app.AlertDialog
import androidx.appcompat.app.AppCompatActivity
import androidx.recyclerview.widget.LinearLayoutManager
import com.example.time_wellness.databinding.ActivityMainBinding
import com.example.time_wellness.databinding.DialogAddReminderBinding
import com.google.firebase.auth.FirebaseAuth
import com.google.firebase.firestore.FirebaseFirestore
import com.google.firebase.firestore.Query

class MainActivity : AppCompatActivity() {

    private lateinit var binding: ActivityMainBinding
    private lateinit var adapter: ReminderAdapter
    private val db = FirebaseFirestore.getInstance()
    private val auth = FirebaseAuth.getInstance()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        setupRecyclerView()
        loadReminders()

        binding.fabAddReminder.setOnClickListener {
            showAddReminderDialog()
        }
    }

    private fun setupRecyclerView() {
        adapter = ReminderAdapter(emptyList())
        binding.rvReminders.layoutManager = LinearLayoutManager(this)
        binding.rvReminders.adapter = adapter
    }

    private fun loadReminders() {
        val userId = auth.currentUser?.uid ?: return
        db.collection("reminders")
            .whereEqualTo("userId", userId)
            .orderBy("timestamp", Query.Direction.DESCENDING)
            .addSnapshotListener { snapshot, e ->
                if (e != null) {
                    Toast.makeText(this, "Error loading reminders", Toast.LENGTH_SHORT).show()
                    return@addSnapshotListener
                }

                val reminders = snapshot?.toObjects(Reminder::class.java) ?: emptyList()
                adapter.updateReminders(reminders)
            }
    }

    private fun showAddReminderDialog() {
        val dialogBinding = DialogAddReminderBinding.inflate(LayoutInflater.from(this))
        val dialog = AlertDialog.Builder(this)
            .setTitle("Add Reminder")
            .setView(dialogBinding.root)
            .create()

        dialogBinding.btnSave.setOnClickListener {
            val title = dialogBinding.etTitle.text.toString()
            val description = dialogBinding.etDescription.text.toString()
            val userId = auth.currentUser?.uid

            if (title.isNotEmpty() && userId != null) {
                val reminder = Reminder(
                    title = title,
                    description = description,
                    timestamp = System.currentTimeMillis(),
                    userId = userId
                )

                db.collection("reminders").add(reminder)
                    .addOnSuccessListener {
                        dialog.dismiss()
                    }
                    .addOnFailureListener {
                        Toast.makeText(this, "Error saving reminder", Toast.LENGTH_SHORT).show()
                    }
            } else {
                Toast.makeText(this, "Title cannot be empty", Toast.LENGTH_SHORT).show()
            }
        }

        dialog.show()
    }
}

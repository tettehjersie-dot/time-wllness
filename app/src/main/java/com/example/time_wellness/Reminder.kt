package com.example.time_wellness

import com.google.firebase.firestore.DocumentId

data class Reminder(
    @DocumentId val id: String? = null,
    val title: String = "",
    val description: String = "",
    val timestamp: Long = 0L,
    val isCompleted: Boolean = false,
    val userId: String = ""
)

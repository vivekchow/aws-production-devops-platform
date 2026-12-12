package com.taskflow.dto;

import com.taskflow.model.TaskStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record TaskRequest(

    @NotBlank(message = "Title is required")
    @Size(max = 150)
    String title,

    @Size(max = 1000)
    String description,

    TaskStatus status

) {}
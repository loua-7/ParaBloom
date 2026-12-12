package com.parabloom.backend.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public final class AuthDtos {

    private AuthDtos() {
    }

    public record RegisterRequest(
            @NotBlank(message = "Le nom est obligatoire")
            @Size(max = 120, message = "Le nom est trop long")
            String name,

            @NotBlank(message = "L'e-mail est obligatoire")
            @Email(message = "Adresse e-mail invalide")
            @Size(max = 180, message = "L'e-mail est trop long")
            String email,

            @Size(max = 30, message = "Le téléphone est trop long")
            String phone,

            @NotBlank(message = "Le mot de passe est obligatoire")
            @Size(min = 8, max = 72, message = "Le mot de passe doit contenir entre 8 et 72 caractères")
            @Pattern(regexp = "^(?=.*[A-Za-z])(?=.*\\d).+$",
                    message = "Le mot de passe doit contenir au moins une lettre et un chiffre")
            String password) {
    }

    public record LoginRequest(
            @NotBlank(message = "L'e-mail est obligatoire")
            @Email(message = "Adresse e-mail invalide")
            String email,

            @NotBlank(message = "Le mot de passe est obligatoire")
            String password) {
    }

    public record ForgotPasswordRequest(
            @NotBlank(message = "L'e-mail est obligatoire")
            @Email(message = "Adresse e-mail invalide")
            String email) {
    }

    public record ResetPasswordRequest(
            @NotBlank(message = "Le jeton est obligatoire") String token,
            @NotBlank(message = "Le mot de passe est obligatoire")
            @Size(min = 8, max = 72, message = "Le mot de passe doit contenir entre 8 et 72 caractères")
            @Pattern(regexp = "^(?=.*[A-Za-z])(?=.*\\d).+$",
                    message = "Le mot de passe doit contenir au moins une lettre et un chiffre")
            String password) {
    }

    public record AuthResponse(String token, UserDtos.UserDto user) {
    }
}

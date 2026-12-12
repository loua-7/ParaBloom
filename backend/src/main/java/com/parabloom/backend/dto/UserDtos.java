package com.parabloom.backend.dto;

import com.parabloom.backend.model.Address;
import com.parabloom.backend.model.User;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public final class UserDtos {

    private UserDtos() {
    }

    /** Public representation of a user: never contains the password hash. */
    public record UserDto(Long id, String name, String email, String phone, String role, boolean active,
                          int loyaltyPoints, String loyaltyTier) {

        public static UserDto from(User user) {
            return new UserDto(
                    user.getId(),
                    user.getName(),
                    user.getEmail(),
                    user.getPhone(),
                    user.getRole().name(),
                    user.isActive(),
                    user.getLoyaltyPoints(),
                    user.getLoyaltyTier());
        }
    }

    public record UpdateProfileRequest(
            @NotBlank(message = "Le nom est obligatoire")
            @Size(max = 120, message = "Le nom est trop long")
            String name,

            @NotBlank(message = "L'e-mail est obligatoire")
            @Email(message = "Adresse e-mail invalide")
            @Size(max = 180, message = "L'e-mail est trop long")
            String email,

            @Size(max = 30, message = "Le téléphone est trop long")
            String phone) {
    }

    public record ChangePasswordRequest(
            @NotBlank(message = "Le mot de passe actuel est obligatoire")
            String currentPassword,

            @NotBlank(message = "Le nouveau mot de passe est obligatoire")
            @Size(min = 8, max = 72, message = "Le nouveau mot de passe doit contenir entre 8 et 72 caractères")
            String newPassword) {
    }

    public record MessageResponse(String message) {
    }

    public record WishlistStatus(boolean inWishlist) {
    }

    public record AddressDto(Long id, String label, String street, String city, String phone,
                             Double latitude, Double longitude) {

        public static AddressDto from(Address address) {
            return new AddressDto(
                    address.getId(),
                    address.getLabel(),
                    address.getStreet(),
                    address.getCity(),
                    address.getPhone(),
                    address.getLatitude(),
                    address.getLongitude());
        }
    }

    public record AddressRequest(
            @NotBlank(message = "Le libellé est obligatoire")
            @Size(max = 40, message = "Le libellé est trop long")
            String label,

            @NotBlank(message = "L'adresse est obligatoire")
            @Size(max = 200, message = "L'adresse est trop longue")
            String street,

            @NotBlank(message = "La ville est obligatoire")
            @Size(max = 120, message = "La ville est trop longue")
            String city,

            @NotBlank(message = "Le téléphone est obligatoire")
            @Size(max = 30, message = "Le téléphone est trop long")
            String phone,

            @DecimalMin(value = "-90", message = "La latitude doit être comprise entre -90 et 90")
            @DecimalMax(value = "90", message = "La latitude doit être comprise entre -90 et 90")
            Double latitude,

            @DecimalMin(value = "-180", message = "La longitude doit être comprise entre -180 et 180")
            @DecimalMax(value = "180", message = "La longitude doit être comprise entre -180 et 180")
            Double longitude) {
    }
}

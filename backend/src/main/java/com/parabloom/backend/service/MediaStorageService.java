package com.parabloom.backend.service;

import com.parabloom.backend.exception.ApiException;
import java.awt.Color;
import java.awt.Graphics2D;
import java.awt.RenderingHints;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Locale;
import java.util.Set;
import java.util.UUID;
import javax.imageio.ImageIO;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

@Service
public class MediaStorageService {

    // JPEG and PNG only: the JDK ImageIO reader used below cannot decode WebP,
    // so accepting WebP uploads would fail validation and skip thumbnails.
    private static final Set<String> ALLOWED_TYPES = Set.of("image/jpeg", "image/png");
    private static final long MAX_SIZE = 5L * 1024 * 1024;

    private final Path root;

    public MediaStorageService(@Value("${app.media.dir:media}") String mediaDir) {
        this.root = Paths.get(mediaDir).toAbsolutePath().normalize();
    }

    public String storeProductImage(MultipartFile file, Long productId) {
        validate(file);
        String ext = extension(file);
        String name = "product-" + productId + "-" + UUID.randomUUID().toString().substring(0, 8) + ext;
        return store(file, root.resolve("products"), name, "/media/products/");
    }

    public String storeBannerImage(MultipartFile file) {
        validate(file);
        String ext = extension(file);
        String name = "banner-" + UUID.randomUUID().toString().substring(0, 8) + ext;
        return store(file, root.resolve("banners"), name, "/media/banners/");
    }

    private String store(MultipartFile file, Path dir, String name, String urlPrefix) {
        try {
            Files.createDirectories(dir);
            Path target = dir.resolve(name).normalize();
            if (!target.startsWith(dir)) throw new ApiException(HttpStatus.BAD_REQUEST, "Nom de fichier invalide");
            Files.write(target, file.getBytes());
            String thumbName = "thumb-" + name.substring(0, name.lastIndexOf('.')) + ".jpg";
            createThumbnail(target, dir.resolve(thumbName));
            return urlPrefix + name;
        } catch (IOException e) {
            throw new ApiException(HttpStatus.INTERNAL_SERVER_ERROR, "Impossible d'enregistrer l'image");
        }
    }

    private void validate(MultipartFile file) {
        if (file == null || file.isEmpty()) throw new ApiException(HttpStatus.BAD_REQUEST, "Image manquante");
        if (file.getSize() > MAX_SIZE) throw new ApiException(HttpStatus.BAD_REQUEST, "Image trop volumineuse (max 5 Mo)");
        String type = file.getContentType() == null ? "" : file.getContentType().toLowerCase(Locale.ROOT);
        if (!ALLOWED_TYPES.contains(type)) throw new ApiException(HttpStatus.BAD_REQUEST, "Type d'image non supporté (JPEG ou PNG)");
        try (InputStream in = file.getInputStream()) {
            if (ImageIO.read(in) == null) throw new ApiException(HttpStatus.BAD_REQUEST, "Fichier image invalide");
        } catch (IOException e) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Fichier image illisible");
        }
    }

    private String extension(MultipartFile file) {
        String type = file.getContentType() == null ? "" : file.getContentType().toLowerCase(Locale.ROOT);
        return "image/png".equals(type) ? ".png" : ".jpg";
    }

    private void createThumbnail(Path source, Path thumbTarget) {
        try (InputStream in = Files.newInputStream(source)) {
            BufferedImage img = ImageIO.read(in);
            if (img == null) return;
            int width = Math.min(320, img.getWidth());
            int height = Math.max(1, (int) Math.round(img.getHeight() * (width / (double) img.getWidth())));
            BufferedImage thumb = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
            Graphics2D g = thumb.createGraphics();
            g.setColor(Color.WHITE);
            g.fillRect(0, 0, width, height);
            g.setRenderingHint(RenderingHints.KEY_INTERPOLATION, RenderingHints.VALUE_INTERPOLATION_BILINEAR);
            g.drawImage(img, 0, 0, width, height, null);
            g.dispose();
            ImageIO.write(thumb, "jpg", thumbTarget.toFile());
        } catch (Exception ignored) {
            // Thumbnail generation is best-effort; original upload remains valid.
        }
    }
}

-- ParaBloom seed catalogue: 10 French parapharmacy products across the six
-- categories, two out of stock, three on sale, four needs, demo reviews and
-- the two promo codes used by the app.
-- The administrator account is NOT seeded here: passwords must be BCrypt
-- hashes and must never be hard-coded, so AdminBootstrap creates it from the
-- ADMIN_EMAIL / ADMIN_PASSWORD environment variables.

INSERT INTO products (id, name, brand, category, price, old_price, rating, review_count, stock, description, image_url) VALUES
(1, 'Crème hydratante visage 24 h', 'Avène', 'Visage', 24.90, 29.90, 4.5, 2, 42,
 'Crème fondante à l''eau thermale d''Avène, hydrate la peau pendant 24 heures et apaise les sensations d''inconfort. Convient aux peaux sensibles.', NULL),
(2, 'Sérum anti-âge éclat', 'La Roche-Posay', 'Visage', 39.90, NULL, 5.0, 1, 18,
 'Sérum concentré en niacinamide et en eau thermale, corrige les taches et ravive l''éclat du teint dès quatre semaines.', NULL),
(3, 'Gel douche douceur', 'Bioderma', 'Hygiène', 8.50, NULL, 0.0, 0, 80,
 'Gel douche surgras sans savon, nettoie sans dessécher et respecte le film hydrolipidique de la peau.', NULL),
(4, 'Huile corporelle bio hydratante', 'Melvita', 'Corps', 19.90, 24.90, 5.0, 1, 25,
 'Huile vierge d''argan bio pressée à froid, nourrit intensément les peaux sèches et laisse un voile satiné.', NULL),
(5, 'Shampooing fortifiant cheveux fins', 'Klorane', 'Cheveux', 12.90, NULL, 0.0, 0, 60,
 'Shampooing à la quinine et aux vitamines B, fortifie les cheveux fins et redonne du volume dès la première utilisation.', NULL),
(6, 'Masque capillaire réparateur', 'René Furterer', 'Cheveux', 22.50, NULL, 0.0, 0, 0,
 'Masque à l''huile de karité et aux céramides, répare les cheveux abîmés et facilite le démêlage.', NULL),
(7, 'Liniment oléo-calcaire bébé', 'Mustela', 'Bébé', 11.90, NULL, 5.0, 1, 35,
 'Liniment à l''huile d''olive et à l''eau de chaux, nettoie et protège la peau fragile de bébé à chaque change.', NULL),
(8, 'Vitamines D3 gouttes bébé', 'Pediakid', 'Bébé', 9.90, NULL, 0.0, 0, 0,
 'Solution buvable à base de vitamine D3, contribue au développement normal des os et des dents du nourrisson.', NULL),
(9, 'Magnésium marin + vitamine B6', 'Juvamine', 'Compléments', 14.90, 17.90, 4.0, 1, 50,
 'Complément alimentaire au magnésium marin et à la vitamine B6, réduit la fatigue et contribue au fonctionnement normal du système nerveux.', NULL),
(10, 'Oméga 3 bio', 'Fleurance Nature', 'Compléments', 18.90, NULL, 0.0, 0, 40,
 'Complément alimentaire bio riche en oméga 3 d''origine végétale, contribue au maintien d''une cholestérolémie normale.', NULL);

SELECT setval(pg_get_serial_sequence('products', 'id'), (SELECT MAX(id) FROM products));

INSERT INTO product_needs (product_id, need) VALUES
(1, 'Peau sèche'),
(1, 'Sans parabène'),
(2, 'Anti-âge'),
(2, 'Sans parabène'),
(3, 'Sans parabène'),
(4, 'Bio'),
(4, 'Peau sèche'),
(5, 'Sans parabène'),
(6, 'Sans parabène'),
(7, 'Sans parabène'),
(10, 'Bio');

INSERT INTO promo_codes (code, discount_percent, active) VALUES
('BLOOM10', 10, TRUE),
('PARA20', 20, TRUE);

INSERT INTO reviews (product_id, author_name, stars, content, verified, created_at) VALUES
(1, 'Claire M.', 5, 'Texture légère et très hydratante, ma peau ne tire plus le soir.', TRUE, NOW() - INTERVAL '12 days'),
(1, 'Sophie L.', 4, 'Bonne crème, un peu chère pour la contenance.', FALSE, NOW() - INTERVAL '8 days'),
(2, 'Nadia B.', 5, 'Mon teint est plus lumineux après trois semaines d''utilisation.', TRUE, NOW() - INTERVAL '5 days'),
(4, 'Julie R.', 5, 'Odeur délicate et peau douce toute la journée.', TRUE, NOW() - INTERVAL '20 days'),
(7, 'Amélie P.', 5, 'Parfait pour le change de bébé, aucune rougeur.', TRUE, NOW() - INTERVAL '3 days'),
(9, 'Karim T.', 4, 'Efficace contre les crampes après le sport.', FALSE, NOW() - INTERVAL '15 days');

SELECT setval(pg_get_serial_sequence('reviews', 'id'), (SELECT MAX(id) FROM reviews));

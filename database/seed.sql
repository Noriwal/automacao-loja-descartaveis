-- Dados de demonstração. Carregue somente em um banco de testes.
BEGIN;
INSERT INTO categories (name, description) VALUES
    ('Copos Descartáveis', 'Copos de plástico e papel para diversas bebidas.'),
    ('Embalagens para Alimentos', 'Embalagens para transporte e armazenamento de alimentos.'),
    ('Talheres Descartáveis', 'Talheres de plástico e biodegradáveis.'),
    ('Pratos Descartáveis', 'Pratos de plástico e papel para refeições.'),
    ('Guardanapos e Toalhas', 'Guardanapos de papel e toalhas descartáveis.')
ON CONFLICT (name) DO NOTHING;

INSERT INTO products (name, description, price, category_id, tags)
SELECT demo.name, demo.description, demo.price, c.id, demo.tags
FROM (VALUES
('Copo Plástico Transparente 200ml', 'Ideal para água e refrigerante. Pacote com 100 unidades.', 12.50, 'Copos Descartáveis', 'copo, plástico, transparente, 200ml, água, refrigerante'),
    ('Copo de Papel Biodegradável 300ml', 'Para bebidas quentes e frias. Pacote com 50 unidades.', 25.00, 'Copos Descartáveis', 'copo, papel, biodegradável, 300ml, quente, frio'),
    ('Embalagem Retangular com Tampa 750ml', 'Para refeições e delivery. Pacote com 20 unidades.', 35.00, 'Embalagens para Alimentos', 'embalagem, retangular, tampa, refeição, delivery'),
    ('Talher Garfo Plástico Branco', 'Garfo descartável resistente. Pacote com 100 unidades.', 10.00, 'Talheres Descartáveis', 'talher, garfo, plástico, branco'),
    ('Prato Fundo de Papel 18cm', 'Para sopas e caldos. Pacote com 50 unidades.', 18.00, 'Pratos Descartáveis', 'prato, fundo, papel, 18cm, sopa, caldo'),
    ('Guardanapo de Papel Folha Dupla', 'Alta absorção. Pacote com 200 unidades.', 8.50, 'Guardanapos e Toalhas', 'guardanapo, papel, folha dupla, absorção'),
    ('Copo Térmico de Isopor 180ml', 'Mantém a temperatura. Pacote com 50 unidades.', 15.00, 'Copos Descartáveis', 'copo, térmico, isopor, 180ml, café'),
    ('Embalagem para Bolo Redonda Pequena', 'Com base e tampa transparente. Pacote com 10 unidades.', 28.00, 'Embalagens para Alimentos', 'embalagem, bolo, redonda, pequena, doce'),
    ('Faca Plástica Descartável', 'Faca resistente para diversos alimentos. Pacote com 100 unidades.', 11.00, 'Talheres Descartáveis', 'talher, faca, plástico'),
    ('Prato Raso de Plástico 23cm', 'Para pratos principais. Pacote com 50 unidades.', 22.00, 'Pratos Descartáveis', 'prato, raso, plástico, 23cm, refeição')
) AS demo(name, description, price, category_name, tags)
JOIN categories c ON c.name = demo.category_name
WHERE NOT EXISTS (SELECT 1 FROM products p WHERE p.name = demo.name AND p.category_id = c.id);
COMMIT;

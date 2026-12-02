CREATE TABLE IF NOT EXISTS categorias (
 id INT AUTO_INCREMENT PRIMARY KEY, nombre VARCHAR(80) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS productos (
 id INT AUTO_INCREMENT PRIMARY KEY, categoria_id INT NOT NULL,
 nombre VARCHAR(120) NOT NULL, precio DECIMAL(10,2) NOT NULL,
 stock INT NOT NULL DEFAULT 0, imagen_url VARCHAR(500) NULL,
 FOREIGN KEY (categoria_id) REFERENCES categorias(id), CHECK(precio >= 0), CHECK(stock >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
INSERT IGNORE INTO categorias (id,nombre) VALUES (1,'Tecnología'),(2,'Accesorios');
INSERT IGNORE INTO productos (id,categoria_id,nombre,precio,stock) VALUES
(1,1,'Teclado inalámbrico',79.90,10),(2,2,'Mouse óptico',39.90,20),(3,2,'Audífonos',59.90,8);

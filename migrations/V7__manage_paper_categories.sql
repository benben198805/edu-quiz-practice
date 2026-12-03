-- Normalize paper categories and keep the latest wrong-category snapshot independently.
CREATE TABLE paper_categories (
  id         INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name       VARCHAR(50) NOT NULL,
  created_at DATETIME NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uk_paper_categories_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO paper_categories (name, created_at)
SELECT DISTINCT category, NOW()
FROM papers
WHERE category IS NOT NULL AND TRIM(category) <> ''
ORDER BY category;

ALTER TABLE papers
  ADD COLUMN category_id INT UNSIGNED NULL DEFAULT NULL AFTER description;

UPDATE papers p
JOIN paper_categories c ON c.name = p.category
SET p.category_id = c.id;

ALTER TABLE papers
  ADD KEY idx_papers_category_id (category_id),
  ADD CONSTRAINT fk_papers_category FOREIGN KEY (category_id)
    REFERENCES paper_categories (id) ON DELETE SET NULL,
  DROP COLUMN category;

ALTER TABLE wrong_questions
  ADD COLUMN category_name VARCHAR(50) NULL DEFAULT NULL AFTER paper_name;

UPDATE wrong_questions w
JOIN papers p ON p.name = w.paper_name
JOIN paper_categories c ON c.id = p.category_id
SET w.category_name = c.name;

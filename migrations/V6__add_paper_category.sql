-- Add one optional classification to each paper. Unmatched existing papers stay unclassified.
ALTER TABLE papers
  ADD COLUMN category VARCHAR(32) NULL DEFAULT NULL AFTER description;

UPDATE papers
SET category = CASE
  WHEN name LIKE '进阶版%' THEN '进阶版'
  WHEN name LIKE '高阶版%' THEN '高阶版'
  WHEN name LIKE '冲刺%' THEN '冲刺'
  WHEN name REGEXP '20[0-9][0-9].*(H1|H2|上半年|下半年)' THEN '真题'
  ELSE NULL
END;

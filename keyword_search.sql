SELECT 
  datetime AS Date,
  source AS Source,
  title AS Subject,
  summary AS Summary,
  UID
FROM `YOUR_PROJECT_ID.YOUR_DATASET_ID.results`
WHERE 
  LOWER(COALESCE(keywords, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(title, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(source, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_law, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_work_of_art, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_event, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_gpe, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_loc, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_org, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_fac, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_norp, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_person, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR LOWER(COALESCE(entity_product, '')) LIKE LOWER(CONCAT('%', COALESCE({{ keywordSearchInput.value }}, ''), '%'))
  OR COALESCE({{ keywordSearchInput.value }}, '') = ''
ORDER BY datetime DESC

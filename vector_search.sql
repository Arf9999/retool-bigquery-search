-- Vector search query should only run when triggered by the button
WITH search_embedding AS (
  SELECT
    ml_generate_embedding_result AS embedding
  FROM
    ML.GENERATE_EMBEDDING(
      -- Replace this with the full path to the model you created in the first step.
      MODEL `YOUR_PROJECT_ID.YOUR_DATASET_ID.search_embedding_model`,
      (
        SELECT
          {{ vectorSearchInput.value }} AS content
      )
    )
)
SELECT
  datetime AS Date,
  source AS Source,
  title AS Subject,
  summary AS Summary,
  UID,
  -- Calculate cosine distance using the newer ML.DISTANCE function
  ML.DISTANCE(content_embedding, search_embedding.embedding, 'COSINE') AS similarity_distance
FROM
  `YOUR_PROJECT_ID.YOUR_DATASET_ID.results`
CROSS JOIN
  search_embedding
WHERE
  content_embedding IS NOT NULL
  -- Filter by the cosine distance
  AND ML.DISTANCE(content_embedding, search_embedding.embedding, 'COSINE') <= {{ distanceSlider.value }}
ORDER BY
  similarity_distance ASC

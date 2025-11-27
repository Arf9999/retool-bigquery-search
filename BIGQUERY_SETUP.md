# BigQuery Vector Search Setup

This guide explains how to set up your BigQuery environment to support the vector search functionality used in the Retool app.

## Prerequisites

-   A Google Cloud Platform (GCP) Project.
-   A BigQuery Dataset (referred to as `YOUR_DATASET_ID`).
-   A table (referred to as `results`) containing your data and embeddings.

## Table Schema

The application expects a table named `results` (or you can rename it in the queries) with at least the following columns:

-   `datetime` (DATE/DATETIME/TIMESTAMP)
-   `source` (STRING)
-   `title` (STRING)
-   `summary` (STRING)
-   `UID` (STRING)
-   `keywords` (STRING) - for keyword search
-   `content_embedding` (ARRAY<FLOAT64>) - The vector embedding of the content.
-   Entity columns (optional, for keyword search): `entity_law`, `entity_work_of_art`, `entity_event`, `entity_gpe`, `entity_loc`, `entity_org`, `entity_fac`, `entity_norp`, `entity_person`, `entity_product`.

## Setting up Vector Search

To enable the `ML.GENERATE_EMBEDDING` and `ML.DISTANCE` functions, you need to set up a remote model in BigQuery that connects to Vertex AI.

### 1. Enable APIs

Enable the following APIs in your GCP project:
-   BigQuery API
-   BigQuery Connection API
-   Vertex AI API

### 2. Create a Cloud Resource Connection

This connection allows BigQuery to interact with Vertex AI.

1.  In the BigQuery console, click **+ ADD** -> **Connections to external data sources**.
2.  Select **Vertex AI remote models, remote functions and BigLake (Cloud Resource)**.
3.  Set **Connection ID** to something like `vertex_ai_conn`.
4.  Select your region (must match your dataset region).
5.  Click **Create connection**.
6.  **Crucial Step**: After creating the connection, go to the **Explorer** pane, expand your project, expand **External connections**, and select the connection you just created.
7.  Copy the **Service Account ID** listed in the connection details (e.g., `bq-conn-12345@bqcx-12345.iam.gserviceaccount.com`).

### 3. Grant Permissions

You must grant the connection's service account permission to use Vertex AI.

1.  Go to **IAM & Admin** -> **IAM** in the GCP Console.
2.  Click **Grant Access**.
3.  Paste the **Service Account ID** you copied in the previous step.
4.  Assign the role **Vertex AI User** (`roles/aiplatform.user`).
5.  Click **Save**.

### 4. Create the Remote Model

Now, create the model in BigQuery that references a Vertex AI embedding model (e.g., `text-embedding-004`).

> [!IMPORTANT]
> **Model Consistency**: The Vertex AI model you specify here (e.g., `text-embedding-004`) **MUST** be the exact same model that was used to generate the `content_embedding` values in your `results` table. If the models differ, the embeddings will exist in different vector spaces, and `ML.DISTANCE` will produce meaningless results.


Run this SQL query in BigQuery:

```sql
CREATE OR REPLACE MODEL `YOUR_PROJECT_ID.YOUR_DATASET_ID.search_embedding_model`
REMOTE WITH CONNECTION `YOUR_PROJECT_ID.YOUR_REGION.vertex_ai_conn`
OPTIONS (
  ENDPOINT = 'text-embedding-004'
);
```

*Replace `YOUR_PROJECT_ID`, `YOUR_DATASET_ID`, `YOUR_REGION`, and `vertex_ai_conn` with your actual values.*

### 5. (Optional) Create a Vector Index

For larger datasets, a vector index significantly improves performance. For smaller datasets, the brute-force `ML.DISTANCE` check (as used in the app) is sufficient.

To create an index:

```sql
CREATE VECTOR INDEX my_vector_index
ON `YOUR_PROJECT_ID.YOUR_DATASET_ID.results`(content_embedding)
OPTIONS(distance_type='COSINE', index_type='IVF');
```

## Verifying the Setup

You can test if the model works by running a simple embedding generation query:

```sql
SELECT
  *
FROM
  ML.GENERATE_EMBEDDING(
    MODEL `YOUR_PROJECT_ID.YOUR_DATASET_ID.search_embedding_model`,
    (SELECT 'Test content' AS content)
  );
```

If this returns a result, your vector search setup is complete!

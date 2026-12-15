# Group 2 Capstone — E-commerce Customer Service Chatbot

TalentSprint Project 6. This prototype uses Streamlit for the customer chat and n8n in Docker for intent routing, order lookups, product enquiries, and store policy answers.

## Prerequisites

- Docker and the group's n8n Docker setup
- Python and the project dependencies
- PostgreSQL for the Streamlit login and n8n chat memory
- OpenAI credentials for the n8n model and embeddings nodes and for DeepEval judging
- Langfuse project credentials if tracing is enabled

## Run the application

1. From the extracted repository folder, copy the password template and set a new local database password in `.env`. Then start the services and create the demo account.

   ```bash
   cp .env.example .env
   # Edit .env and replace the placeholder password before continuing.
   docker compose up -d --wait
   bash setup_demo_login.sh
   ```

   The script prompts for your CUST901 login password. Use the password you choose there when signing into Streamlit. The database password in `.env` is separate. This Compose stack is for a fresh setup with its own volumes. If your existing demo occupies ports 5678 or 5432, use your existing stack for the demo and run the fresh setup separately when those ports are available.

2. Open n8n at http://localhost:5678 and complete its local account setup. Import `n8n_workflow.json` and import `Customer_Data_Demo.csv` once into a Data Table. In `get_order_verified`, `list_customer_orders`, and `get_customer_profile`, select the newly imported table in the node settings.
3. Create the OpenAI credential in n8n and select it in the model and embedding nodes. For n8n's PostgreSQL chat memory, create a PostgreSQL credential with host `postgres`, port `5432`, database `ecommerce_db`, user `postgres`, and the password from `.env`. Select it in the memory nodes. If using Langfuse tracing, configure the workflow's Langfuse credential as well.
4. Activate the imported workflow and upload `store_policy.pdf` through the ingestion form. The policy index is in memory, so reload the PDF if it is empty after a restart.
5. Copy `.streamlit/secrets.example.toml` to `.streamlit/secrets.toml`. For Streamlit on the Mac use host `localhost`, port `5432`, database `ecommerce_db`, user `postgres`, and the database password from `.env`. Then launch the app:

   ```bash
   python3 -m pip install -r requirements.txt
   python3 -m streamlit run demo_orders.py
   ```

   Streamlit sends requests to `http://localhost:5678/webhook/ecommerce-capstone-v2`.

6. Sign in as CUST901 using the password you entered in step 1. Ask for the tracking ID of ORD9002 and verify `TRK9002`. Then ask about ORD1002 and verify that the assistant discloses no order details.

## Evaluation

The policy benchmark used 20 questions. The final run averaged **80.33% G-Eval correctness** and **92.50% answer relevance**, with a **7.737-second** mean response time.

The order benchmark used four CUST901 cases. The final rerun averaged **83.16% G-Eval correctness**. The cases covered order history, tracking, refund status and amount, and cross-account disclosure.

With the demo workflow running, run these from the folder containing the evaluation scripts:

```bash
python3 rag_check.py --all
python3 rag_check.py --judge
python3 db_check.py --all
python3 db_check.py --judge
```

The scripts reuse collected replies and scores. Move any previous result files to a backup folder before starting a fresh run. Enter the OpenAI key at the hidden prompt or supply it through your local environment.

## Demo scope

The product catalog covers a laptop bag, wireless mouse, and USB-C charger. Order responses use demo records, and policy responses use the uploaded PDF. The evaluation figures describe this prototype and its test cases.

## Included data and setup scope

- `Customer_Data_Demo.csv` contains the original 94 records and all four CUST901 demo orders.
- `results.csv` and `db_results.csv` are the final saved evaluation results.
- The fresh setup provisions CUST901. The Streamlit order picker uses its built-in order index for CUST901. To enable the picker fallback for additional accounts outside that index, provision the optional `public.orders` table with `customer_id` and `order_id`.

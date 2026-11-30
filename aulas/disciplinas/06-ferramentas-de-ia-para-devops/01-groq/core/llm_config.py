import os
from dotenv import load_dotenv
from crewai import LLM

load_dotenv()

# Centraliza a inteligência do projeto
nexus_llm = LLM(
    model="groq/openai/gpt-oss-20b",
    api_key=os.getenv("GROQ_API_KEY"),
    temperature=0.2,
    # Free tier do Groq: 8000 TPM. Limita a resposta e re-tenta com backoff em 429.
    max_tokens=2048,
    num_retries=5
)
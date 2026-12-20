
import logging
import re
import requests

logger = logging.getLogger(__name__)

OLLAMA_URL = "http://localhost:11434/api/generate"
MODEL_NAME = "qwen2.5:3b"


def remove_numerical_claims(text):
    """Remove sentences containing explicit numerical claims."""

    sentences = re.split(r"(?<=[.!?])\s+", text)

    safe_sentences = []

    for sentence in sentences:
        if re.search(r"\d|[%$₹€£]", sentence):
            logger.warning(
                "Removed AI sentence containing numerical figures."
            )
            continue

        safe_sentences.append(sentence)

    return " ".join(safe_sentences).strip()


def explain_result(question, intent, rows):

    if not rows:
        return (
            "The query completed successfully, but no matching "
            "records were returned."
        )

    prompt = f"""
You are a professional retail business analyst.

Analyze the verified Rossmann retail data below.

Business question:
{question}

Analysis category:
{intent}

Fabric SQL results:
{rows}

Your task:
Explain the business meaning of the results.

Strict requirements:
- Do not write any numbers or numerical figures.
- Do not mention store IDs, dates, percentages or currency.
- Do not repeat SQL values.
- Do not create numbered lists.
- Do not invent business facts.
- Clearly distinguish possible explanations from proven findings.
- Keep the response concise and useful.
- Avoid repeating the same observation.
- Do not produce generic recommendations unrelated to the results.

Use these headings:

Business Summary
Key Observations
Business Insights
Recommendations

Write short paragraphs and bullet points.
"""

    payload = {
        "model": MODEL_NAME,
        "prompt": prompt,
        "stream": False,
        "options": {
            "temperature": 0.1,
            "num_ctx": 4096,
            "num_predict": 600
        }
    }

    try:
        response = requests.post(
            OLLAMA_URL,
            json=payload,
            timeout=(5, 120)
        )

        response.raise_for_status()

        result = response.json()

        explanation = result.get("response", "").strip()

        if not explanation:
            return (
                "The AI did not return an explanation. "
                "Please refer to the verified Fabric SQL results."
            )

        explanation = remove_numerical_claims(explanation)

        if not explanation:
            return (
                "The AI response contained numerical claims "
                "that were removed. Please refer to the verified "
                "Fabric SQL results."
            )

        return explanation

    except requests.exceptions.Timeout:
        logger.exception("Ollama request timed out.")
        return (
            "The AI explanation timed out. "
            "Please refer to the verified Fabric SQL results."
        )

    except requests.exceptions.RequestException:
        logger.exception("Ollama request failed.")
        return (
            "The AI explanation service could not be reached. "
            "Please refer to the verified Fabric SQL results."
        )

    except Exception:
        logger.exception("Unexpected AI explanation error.")
        return (
            "The AI explanation could not be generated. "
            "Please refer to the verified Fabric SQL results."
        )

import logging
import time
from pathlib import Path

import pandas as pd
import streamlit as st

from chatbot import answer_question
from ai_explainer import explain_result


# --------------------------------------------------
# 1. Application logging
# --------------------------------------------------

BASE_DIR = Path(__file__).resolve().parent
LOG_DIR = BASE_DIR / "logs"

LOG_DIR.mkdir(exist_ok=True)

logging.basicConfig(
    filename=LOG_DIR / "chatbot_activity.log",
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    force=True
)

logger = logging.getLogger(__name__)


# --------------------------------------------------
# 2. Streamlit configuration
# --------------------------------------------------

st.set_page_config(
    page_title="Rossmann AI Assistant",
    page_icon="📊",
    layout="wide"
)

st.title("Rossmann Retail AI Assistant")

st.caption(
    "Ask business questions using integrated "
    "Microsoft Fabric analytics and local AI."
)

st.info(
    "Data source: LH_Rossmann_Integrated | "
    "Table: analytics.fct_daily_sales"
)


# --------------------------------------------------
# 3. Session state
# --------------------------------------------------

if "messages" not in st.session_state:
    st.session_state.messages = []


# --------------------------------------------------
# 4. Suggested business questions
# --------------------------------------------------

st.subheader("Suggested business questions")

examples = [
    "Give me an overall sales summary",
    "Show me the top 10 stores",
    "What are the monthly sales trends?",
    "Compare promotional and non-promotional sales",
    "Which store type performs best?",
    "Show me holiday sales performance"
]

columns = st.columns(2)

for index, example in enumerate(examples):

    with columns[index % 2]:
        st.markdown(f"- {example}")

st.divider()


# --------------------------------------------------
# 5. Display previous conversation
# --------------------------------------------------

for message in st.session_state.messages:

    with st.chat_message(message["role"]):

        st.markdown(message["content"])

        if message.get("data") is not None:

            st.subheader("Verified Fabric SQL results")

            st.dataframe(
                pd.DataFrame(message["data"]),
                use_container_width=True
            )

        if message.get("sql"):

            with st.expander("View SQL query"):
                st.code(
                    message["sql"],
                    language="sql"
                )

        if message.get("fabric_time") is not None:

            st.caption(
                f"Fabric query time: "
                f"{message['fabric_time']:.2f} seconds"
            )

        if message.get("ai_time") is not None:

            st.caption(
                f"AI explanation time: "
                f"{message['ai_time']:.2f} seconds"
            )


# --------------------------------------------------
# 6. Receive user question
# --------------------------------------------------

question = st.chat_input(
    "Ask a retail business question..."
)


if question:

    st.session_state.messages.append({
        "role": "user",
        "content": question
    })

    logger.info("Question received: %s", question)

    with st.chat_message("user"):
        st.markdown(question)

    with st.chat_message("assistant"):

        result = None
        data = None
        sql = None
        fabric_time = None
        ai_time = None

        # ------------------------------------------
        # 7. Fabric data retrieval
        # ------------------------------------------

        try:

            fabric_start = time.perf_counter()

            logger.info("Starting Fabric data retrieval")

            with st.status(
                "Connecting to Microsoft Fabric...",
                expanded=True
            ) as fabric_status:

                st.write("Selecting the business SQL query...")

                st.write(
                    "Executing query against "
                    "LH_Rossmann_Integrated..."
                )

                result = answer_question(question)

                fabric_time = (
                    time.perf_counter() - fabric_start
                )

                if not result["success"]:

                    fabric_status.update(
                        label="Question not recognized",
                        state="error"
                    )

                    response_text = result["message"]

                    st.warning(response_text)

                    st.session_state.messages.append({
                        "role": "assistant",
                        "content": response_text,
                        "data": None,
                        "sql": None,
                        "fabric_time": fabric_time,
                        "ai_time": None
                    })

                    logger.warning(
                        "Unrecognized question: %s",
                        question
                    )

                    st.stop()

                data = result["rows"]
                sql = result["sql"]

                fabric_status.update(
                    label="Fabric data retrieved successfully",
                    state="complete"
                )

            logger.info(
                "Fabric completed in %.2f seconds",
                fabric_time
            )

            # --------------------------------------
            # 8. Display verified SQL results
            # --------------------------------------

            st.success(
                f"Fabric returned {len(data)} result rows."
            )

            st.caption(
                "The following figures are returned directly "
                "from Microsoft Fabric SQL."
            )

            st.caption(
                f"Fabric execution time: "
                f"{fabric_time:.2f} seconds"
            )

            st.subheader("Verified Fabric SQL results")

            if data:

                st.dataframe(
                    pd.DataFrame(data),
                    use_container_width=True
                )

            else:

                st.info("The query returned no records.")

            with st.expander("View SQL query"):

                st.code(sql, language="sql")

        except Exception as error:

            logger.exception("Fabric retrieval failed")

            response_text = (
                f"Fabric data retrieval failed: {error}"
            )

            st.error(response_text)

            st.session_state.messages.append({
                "role": "assistant",
                "content": response_text,
                "data": None,
                "sql": None,
                "fabric_time": None,
                "ai_time": None
            })

            st.stop()

        # ------------------------------------------
        # 9. Ollama AI explanation
        # ------------------------------------------

        st.subheader("AI business interpretation")

        st.caption(
            "Ollama provides qualitative interpretation. "
            "Use the verified Fabric results above for "
            "all numerical figures."
        )

        try:

            ai_start = time.perf_counter()

            logger.info("Starting Ollama explanation")

            with st.spinner(
                "Ollama Qwen 2.5 3B is analysing "
                "the verified Fabric results..."
            ):

                response_text = explain_result(
                    question,
                    result["intent"],
                    data
                    )

            ai_time = time.perf_counter() - ai_start

            logger.info(
                "Ollama completed in %.2f seconds",
                ai_time
            )

            st.markdown(response_text)

            st.caption(
                f"AI explanation time: "
                f"{ai_time:.2f} seconds"
            )

        except Exception as error:

            logger.exception("Ollama explanation failed")

            response_text = (
                "The Fabric query succeeded, but the AI "
                f"explanation could not be generated: {error}"
            )

            st.warning(response_text)

            st.info(
                "Your verified SQL results are still available "
                "above. You can retry the AI explanation later."
            )

        # ------------------------------------------
        # 10. Save conversation
        # ------------------------------------------

        st.session_state.messages.append({
            "role": "assistant",
            "content": response_text,
            "data": data,
            "sql": sql,
            "fabric_time": fabric_time,
            "ai_time": ai_time
        })

        if ai_time is not None:

            st.success(
                "Your business question has been processed."
            )

            st.caption(
                f"Total processing time: "
                f"{fabric_time + ai_time:.2f} seconds"
            )

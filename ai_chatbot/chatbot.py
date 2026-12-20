
import re

from queries import SQL_QUERIES
from fabric_db import run_query


INTENT_PATTERNS = {

    "missing_records": [
        r"missing\s+(sales\s+)?records?",
        r"missing\s+data",
        r"sales\s+(are\s+)?missing",
        r"no\s+records?",
        r"where.*(missing|no records)",
        r"store.*date.*missing",
        r"records?.*not\s+available"
    ],

    "negative_sales": [
        r"negative\s*sales",
        r"sales\s*below\s*zero",
        r"negative\s*revenue",
        r"any\s*negative",
        r"sales.*less\s+than\s+zero"
    ],

    "zero_sales": [
        r"zero\s*sales",
        r"no\s*sales",
        r"sales\s*equal\s*to\s*zero",
        r"stores?\s*with\s*no\s*sales",
        r"sales.*zero",
        r"which\s+stores?.*zero"
    ],

    "closed_stores": [
        r"closed\s*stores?",
        r"store\s*closures?",
        r"stores?\s*that\s*were\s*closed",
        r"closed\s*days?",
        r"when.*stores?.*closed"
    ],

    "top_stores": [
        r"top\s*(10|ten)?\s*stores?",
        r"best\s*stores?",
        r"highest\s*sales\s*stores?",
        r"top\s*performing\s*stores?",
        r"best\s*performing\s*stores?",
        r"highest\s*performing\s*stores?"
    ],

    "monthly_sales": [
        r"monthly",
        r"month",
        r"sales\s*trend",
        r"sales\s*over\s*time",
        r"month\s*wise\s*sales"
    ],

    "promotion": [
        r"promotion",
        r"promotions",
        r"promo",
        r"discount"
    ],

    "store_type": [
        r"store\s*types?",
        r"storetype",
        r"type\s*of\s*store"
    ],

    "holiday": [
        r"holiday",
        r"holidays",
        r"school\s*holiday",
        r"state\s*holiday"
    ],

    "customer_analysis": [
        r"customer\s*analysis",
        r"customer\s*performance",
        r"customer\s*trend",
        r"average\s*customers?",
        r"total\s*customers?\s*by",
        r"customers?\s*by\s*weekday",
        r"customer\s*behaviour",
        r"customer\s*behavior",
        r"how\s*many\s*customers?"
    ],

    "weekday_sales": [
        r"weekday\s*sales",
        r"daily\s*sales",
        r"sales\s*by\s*weekday",
        r"sales\s*by\s*day",
        r"day\s*of\s*week",
        r"which\s*day",
        r"best\s*day"
    ],

    "summary": [
        r"summary",
        r"overall",
        r"total\s*sales",
        r"total\s*customers",
        r"how\s*many\s*stores",
        r"business\s*overview",
        r"business\s*performance"
    ]
}


def detect_intent(question):

    question = question.lower().strip()

    for intent, patterns in INTENT_PATTERNS.items():

        for pattern in patterns:

            if re.search(pattern, question):
                return intent

    return None


def answer_question(question):

    intent = detect_intent(question)

    if intent is None:

        return {
            "success": False,
            "message": (
                "I couldn't identify that business question. "
                "Try asking about overall sales, top stores, "
                "monthly trends, promotions, store types, "
                "holidays, customers, weekday sales, zero sales, "
                "closed stores, negative sales or missing records."
            )
        }

    sql = SQL_QUERIES[intent]

    rows = run_query(sql)

    return {
        "success": True,
        "intent": intent,
        "rows": rows,
        "sql": sql
    }

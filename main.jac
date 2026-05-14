"""Expense Tracker - Entry Point.

Imports server-side symbols and mounts the client app.
"""

import from services.expenseService {
    Category, Expense, CategorySummary, ExpenseItem,
    add_category, get_categories, add_expense, get_expenses,
    get_category_summaries, delete_category, delete_expense,
    get_total_spending, get_total_budget
}

cl import from .index { ClientApp }

to cl:

def:pub app() -> JsxElement {
    return <ClientApp />;
}

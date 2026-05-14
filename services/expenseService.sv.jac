"""Expense Tracker Service - Categories with limits and expenses."""

import from jaclang.core.llms { Anthropic }

glob llm = Anthropic(model_name="claude-sonnet-4-20250514");

node Category {
    has name: str;
    has max_limit: float;
    has color: str = "#f59e0b";
    has icon: str = "📦";
}

node Expense {
    has amount: float;
    has description: str;
    has date: str;
    has category_id: str;
}

edge HasCategory {}
edge HasExpense {}
edge BelongsTo {}

obj CategorySummary {
    has id: str;
    has name: str;
    has max_limit: float;
    has spent: float;
    has remaining: float;
    has percentage: float;
    has color: str;
    has icon: str;
}

obj ExpenseItem {
    has id: str;
    has amount: float;
    has description: str;
    has date: str;
    has category_id: str;
    has category_name: str;
}

# Create a new category with a spending limit
def:pub add_category(name: str, max_limit: float, color: str, icon: str) -> Category {
    cat = Category(name=name, max_limit=max_limit, color=color, icon=icon);
    root ++> cat;
    return cat;
}

# Get all categories
def:pub get_categories() -> list[Category] {
    return [root -->][?:Category];
}

# Add an expense to a category
def:pub add_expense(amount: float, description: str, date: str, category_id: str) -> Expense | None {
    for cat in [root -->][?:Category] {
        if jid(cat) == category_id {
            expense = Expense(amount=amount, description=description, date=date, category_id=category_id);
            root ++> expense;
            cat +>:BelongsTo:+> expense;
            return expense;
        }
    }
    return None;
}

# Get all expenses
def:pub get_expenses() -> list[ExpenseItem] {
    result: list[ExpenseItem] = [];
    categories = [root -->][?:Category];
    
    for exp in [root -->][?:Expense] {
        cat_name = "Unknown";
        for cat in categories {
            if jid(cat) == exp.category_id {
                cat_name = cat.name;
            }
        }
        result.append(ExpenseItem(
            id=jid(exp),
            amount=exp.amount,
            description=exp.description,
            date=exp.date,
            category_id=exp.category_id,
            category_name=cat_name
        ));
    }
    return result;
}

# Get category summaries with spending totals
def:pub get_category_summaries() -> list[CategorySummary] {
    result: list[CategorySummary] = [];
    categories = [root -->][?:Category];
    expenses = [root -->][?:Expense];
    
    for cat in categories {
        spent: float = 0.0;
        for exp in expenses {
            if exp.category_id == jid(cat) {
                spent = spent + exp.amount;
            }
        }
        remaining = cat.max_limit - spent;
        percentage = (spent / cat.max_limit * 100.0) if cat.max_limit > 0 else 0.0;
        
        result.append(CategorySummary(
            id=jid(cat),
            name=cat.name,
            max_limit=cat.max_limit,
            spent=spent,
            remaining=remaining,
            percentage=percentage,
            color=cat.color,
            icon=cat.icon
        ));
    }
    return result;
}

# Delete a category
def:pub delete_category(category_id: str) -> bool {
    for cat in [root -->][?:Category] {
        if jid(cat) == category_id {
            del cat;
            return True;
        }
    }
    return False;
}

# Delete an expense
def:pub delete_expense(expense_id: str) -> bool {
    for exp in [root -->][?:Expense] {
        if jid(exp) == expense_id {
            del exp;
            return True;
        }
    }
    return False;
}

# Get total spending across all categories
def:pub get_total_spending() -> float {
    total: float = 0.0;
    for exp in [root -->][?:Expense] {
        total = total + exp.amount;
    }
    return total;
}

# Get total budget (sum of all category limits)
def:pub get_total_budget() -> float {
    total: float = 0.0;
    for cat in [root -->][?:Category] {
        total = total + cat.max_limit;
    }
    return total;
}

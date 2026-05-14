import from "@jac/runtime" { jacLogout, useNavigate }

sv import from ..services.expenseService {
    Category, CategorySummary, ExpenseItem,
    add_category, get_categories, add_expense, get_expenses,
    get_category_summaries, delete_category, delete_expense,
    get_total_spending, get_total_budget
}

def:pub page() -> JsxElement {
    has categories: list[CategorySummary] = [];
    has expenses: list[ExpenseItem] = [];
    has total_spent: float = 0.0;
    has total_budget: float = 0.0;
    has loading: bool = True;
    has show_category_form: bool = False;
    has show_expense_form: bool = False;
    has selected_category: str = "";
    
    has new_cat_name: str = "";
    has new_cat_limit: str = "";
    has new_cat_color: str = "#f59e0b";
    has new_cat_icon: str = "📦";
    
    has new_exp_amount: str = "";
    has new_exp_desc: str = "";
    has new_exp_date: str = "";
    has new_exp_category: str = "";

    navigate = useNavigate();

    async can with entry {
        await load_data();
    }

    async def load_data() -> None {
        loading = True;
        cat_result = get_category_summaries();
        exp_result = get_expenses();
        spent_result = get_total_spending();
        budget_result = get_total_budget();
        
        if cat_result {
            categories = cat_result;
        }
        if exp_result {
            expenses = exp_result;
        }
        if spent_result {
            total_spent = spent_result;
        }
        if budget_result {
            total_budget = budget_result;
        }
        if len(categories) > 0 {
            new_exp_category = categories[0].id;
        }
        loading = False;
    }

    def handle_logout(e: MouseEvent) -> None {
        jacLogout();
        navigate("/login");
    }

    def toggle_category_form(e: MouseEvent) -> None {
        show_category_form = not show_category_form;
        show_expense_form = False;
    }

    def toggle_expense_form(e: MouseEvent) -> None {
        show_expense_form = not show_expense_form;
        show_category_form = False;
    }

    async def handle_add_category(e: FormEvent) -> None {
        e.preventDefault();
        if new_cat_name and new_cat_limit {
            limit_val = float(new_cat_limit);
            add_category(new_cat_name, limit_val, new_cat_color, new_cat_icon);
            new_cat_name = "";
            new_cat_limit = "";
            new_cat_color = "#f59e0b";
            new_cat_icon = "📦";
            show_category_form = False;
            await load_data();
        }
    }

    async def handle_add_expense(e: FormEvent) -> None {
        e.preventDefault();
        if new_exp_amount and new_exp_desc and new_exp_category {
            amount_val = float(new_exp_amount);
            date_val = new_exp_date if new_exp_date else "Today";
            add_expense(amount_val, new_exp_desc, date_val, new_exp_category);
            new_exp_amount = "";
            new_exp_desc = "";
            new_exp_date = "";
            show_expense_form = False;
            await load_data();
        }
    }

    async def handle_delete_expense(expense_id: str) -> None {
        delete_expense(expense_id);
        await load_data();
    }

    async def handle_delete_category(category_id: str) -> None {
        delete_category(category_id);
        await load_data();
    }

    def on_cat_name_change(e: ChangeEvent) -> None {
        new_cat_name = e.target.value;
    }

    def on_cat_limit_change(e: ChangeEvent) -> None {
        new_cat_limit = e.target.value;
    }

    def on_cat_color_change(e: ChangeEvent) -> None {
        new_cat_color = e.target.value;
    }

    def on_cat_icon_change(e: ChangeEvent) -> None {
        new_cat_icon = e.target.value;
    }

    def on_exp_amount_change(e: ChangeEvent) -> None {
        new_exp_amount = e.target.value;
    }

    def on_exp_desc_change(e: ChangeEvent) -> None {
        new_exp_desc = e.target.value;
    }

    def on_exp_date_change(e: ChangeEvent) -> None {
        new_exp_date = e.target.value;
    }

    def on_exp_category_change(e: ChangeEvent) -> None {
        new_exp_category = e.target.value;
    }

    overall_percentage = (total_spent / total_budget * 100.0) if total_budget > 0 else 0.0;

    icon_options: list[str] = ["📦", "🍔", "🚗", "🏠", "💡", "🎮", "👕", "💊", "📚", "✈️", "🎬", "💳"];

    if loading {
        return (
            <div className="min-h-screen bg-background flex items-center justify-center">
                <div className="text-center">
                    <div className="w-12 h-12 border-4 border-primary border-t-transparent rounded-full animate-spin mx-auto mb-4"></div>
                    <p className="text-muted-foreground">Loading your expenses...</p>
                </div>
            </div>
        );
    }

    return (
        <div className="min-h-screen bg-background">
            <header className="border-b border-border bg-surface/50 backdrop-blur-sm sticky top-0 z-10">
                <div className="max-w-7xl mx-auto px-6 py-4 flex items-center justify-between">
                    <div className="flex items-center gap-3">
                        <span className="text-2xl">{"💰"}</span>
                        <h1 className="text-xl font-bold text-foreground">ExpenseTracker</h1>
                    </div>
                    <button onClick={handle_logout} className="btn btn-ghost text-sm">
                        Sign out
                    </button>
                </div>
            </header>

            <main className="max-w-7xl mx-auto px-6 py-8">
                <div className="grid lg:grid-cols-3 gap-6 mb-8">
                    <div className="card p-6">
                        <p className="text-muted-foreground text-sm mb-1">Total Budget</p>
                        <p className="text-3xl font-bold text-foreground">{"$" + str(int(total_budget))}</p>
                    </div>
                    <div className="card p-6">
                        <p className="text-muted-foreground text-sm mb-1">Total Spent</p>
                        <p className="text-3xl font-bold text-primary">{"$" + str(int(total_spent))}</p>
                    </div>
                    <div className="card p-6">
                        <p className="text-muted-foreground text-sm mb-1">Remaining</p>
                        <p className={"text-3xl font-bold " + ("text-success" if total_budget - total_spent >= 0 else "text-destructive")}>
                            {"$" + str(int(total_budget - total_spent))}
                        </p>
                    </div>
                </div>

                <div className="relative h-3 bg-muted rounded-full overflow-hidden mb-8">
                    <div 
                        className={"h-full rounded-full transition-all duration-500 " + ("bg-success" if overall_percentage < 80 else ("bg-primary" if overall_percentage < 100 else "bg-destructive"))}
                        style={{"width": str(min(overall_percentage, 100)) + "%"}}
                    ></div>
                </div>

                <div className="flex flex-wrap gap-4 mb-8">
                    <button onClick={toggle_category_form} className="btn btn-primary">
                        {"+ Add Category"}
                    </button>
                    <button onClick={toggle_expense_form} className="btn btn-secondary" disabled={len(categories) == 0}>
                        {"+ Add Expense"}
                    </button>
                </div>

                {show_category_form and (
                    <div className="card p-6 mb-8">
                        <h3 className="text-lg font-bold text-foreground mb-4">Add New Category</h3>
                        <form onSubmit={handle_add_category} className="grid md:grid-cols-4 gap-4">
                            <div>
                                <label className="block text-sm text-muted-foreground mb-2">Category Name</label>
                                <input 
                                    type="text" 
                                    value={new_cat_name} 
                                    onChange={on_cat_name_change}
                                    placeholder="e.g., Food, Transport"
                                    className="input w-full"
                                />
                            </div>
                            <div>
                                <label className="block text-sm text-muted-foreground mb-2">Max Limit ($)</label>
                                <input 
                                    type="number" 
                                    value={new_cat_limit} 
                                    onChange={on_cat_limit_change}
                                    placeholder="500"
                                    className="input w-full"
                                />
                            </div>
                            <div>
                                <label className="block text-sm text-muted-foreground mb-2">Icon</label>
                                <select value={new_cat_icon} onChange={on_cat_icon_change} className="input w-full">
                                    {[<option key={icon} value={icon}>{icon}</option> for icon in icon_options]}
                                </select>
                            </div>
                            <div className="flex items-end">
                                <button type="submit" className="btn btn-primary w-full">
                                    Add Category
                                </button>
                            </div>
                        </form>
                    </div>
                )}

                {show_expense_form and len(categories) > 0 and (
                    <div className="card p-6 mb-8">
                        <h3 className="text-lg font-bold text-foreground mb-4">Add New Expense</h3>
                        <form onSubmit={handle_add_expense} className="grid md:grid-cols-5 gap-4">
                            <div>
                                <label className="block text-sm text-muted-foreground mb-2">Amount ($)</label>
                                <input 
                                    type="number" 
                                    value={new_exp_amount} 
                                    onChange={on_exp_amount_change}
                                    placeholder="25.00"
                                    className="input w-full"
                                    step="0.01"
                                />
                            </div>
                            <div>
                                <label className="block text-sm text-muted-foreground mb-2">Description</label>
                                <input 
                                    type="text" 
                                    value={new_exp_desc} 
                                    onChange={on_exp_desc_change}
                                    placeholder="Lunch at cafe"
                                    className="input w-full"
                                />
                            </div>
                            <div>
                                <label className="block text-sm text-muted-foreground mb-2">Category</label>
                                <select value={new_exp_category} onChange={on_exp_category_change} className="input w-full">
                                    {categories and [<option key={cat.id} value={cat.id}>{cat.icon + " " + cat.name}</option> for cat in categories]}
                                </select>
                            </div>
                            <div>
                                <label className="block text-sm text-muted-foreground mb-2">Date</label>
                                <input 
                                    type="date" 
                                    value={new_exp_date} 
                                    onChange={on_exp_date_change}
                                    className="input w-full"
                                />
                            </div>
                            <div className="flex items-end">
                                <button type="submit" className="btn btn-primary w-full">
                                    Add Expense
                                </button>
                            </div>
                        </form>
                    </div>
                )}

                <div className="grid lg:grid-cols-2 gap-8">
                    <div>
                        <h2 className="text-xl font-bold text-foreground mb-4">Categories</h2>
                        {len(categories) == 0 and (
                            <div className="card p-8 text-center">
                                <span className="text-4xl mb-4 block">{"📊"}</span>
                                <p className="text-muted-foreground">No categories yet. Add your first category to start tracking!</p>
                            </div>
                        )}
                        <div className="space-y-4">
                            {categories and [<CategoryCard 
                                key={cat.id}
                                category={cat}
                                onDelete={handle_delete_category}
                            /> for cat in categories]}
                        </div>
                    </div>

                    <div>
                        <h2 className="text-xl font-bold text-foreground mb-4">Recent Expenses</h2>
                        {len(expenses) == 0 and (
                            <div className="card p-8 text-center">
                                <span className="text-4xl mb-4 block">{"💸"}</span>
                                <p className="text-muted-foreground">No expenses recorded yet. Add your first expense!</p>
                            </div>
                        )}
                        <div className="space-y-3">
                            {expenses and [<ExpenseRow 
                                key={exp.id}
                                expense={exp}
                                onDelete={handle_delete_expense}
                            /> for exp in expenses]}
                        </div>
                    </div>
                </div>
            </main>
        </div>
    );
}

def:pub CategoryCard(category: CategorySummary, onDelete: Any) -> JsxElement {
    has confirming_delete: bool = False;

    percentage = category.percentage;
    is_over = percentage >= 100;
    is_warning = percentage >= 80 and percentage < 100;

    async def handle_delete() -> None {
        if onDelete {
            onDelete(category.id);
        }
    }

    def toggle_confirm(e: MouseEvent) -> None {
        confirming_delete = not confirming_delete;
    }

    def confirm_delete(e: MouseEvent) -> None {
        handle_delete();
    }

    progress_color = "bg-destructive" if is_over else ("bg-primary" if is_warning else "bg-success");
    text_color = "text-destructive" if is_over else ("text-primary" if is_warning else "text-success");

    return (
        <div className="card p-5">
            <div className="flex items-start justify-between mb-3">
                <div className="flex items-center gap-3">
                    <span className="text-2xl">{category.icon}</span>
                    <div>
                        <h3 className="font-semibold text-foreground">{category.name}</h3>
                        <p className="text-sm text-muted-foreground">{"Limit: $" + str(int(category.max_limit))}</p>
                    </div>
                </div>
                <div className="text-right">
                    <p className={"text-lg font-bold " + text_color}>
                        {"$" + str(int(category.spent))}
                    </p>
                    <p className="text-xs text-muted-foreground">
                        {str(int(percentage)) + "% used"}
                    </p>
                </div>
            </div>
            
            <div className="relative h-2 bg-muted rounded-full overflow-hidden mb-3">
                <div 
                    className={"h-full rounded-full transition-all duration-300 " + progress_color}
                    style={{"width": str(min(percentage, 100)) + "%"}}
                ></div>
            </div>

            <div className="flex items-center justify-between text-sm">
                <span className="text-muted-foreground">
                    {"$" + str(int(category.remaining)) + " remaining"}
                </span>
                {not confirming_delete and (
                    <button onClick={toggle_confirm} className="text-muted-foreground hover:text-destructive transition-colors">
                        {"🗑️"}
                    </button>
                )}
                {confirming_delete and (
                    <div className="flex gap-2">
                        <button onClick={confirm_delete} className="text-xs text-destructive hover:underline">
                            Delete
                        </button>
                        <button onClick={toggle_confirm} className="text-xs text-muted-foreground hover:underline">
                            Cancel
                        </button>
                    </div>
                )}
            </div>
        </div>
    );
}

def:pub ExpenseRow(expense: ExpenseItem, onDelete: Any) -> JsxElement {
    has confirming_delete: bool = False;

    async def handle_delete() -> None {
        if onDelete {
            onDelete(expense.id);
        }
    }

    def toggle_confirm(e: MouseEvent) -> None {
        confirming_delete = not confirming_delete;
    }

    def confirm_delete(e: MouseEvent) -> None {
        handle_delete();
    }

    return (
        <div className="card p-4 flex items-center justify-between">
            <div className="flex-1">
                <p className="font-medium text-foreground">{expense.description}</p>
                <p className="text-sm text-muted-foreground">
                    {expense.category_name + " • " + expense.date}
                </p>
            </div>
            <div className="flex items-center gap-4">
                <span className="text-lg font-bold text-primary">
                    {"$" + str(int(expense.amount))}
                </span>
                {not confirming_delete and (
                    <button onClick={toggle_confirm} className="text-muted-foreground hover:text-destructive transition-colors">
                        {"🗑️"}
                    </button>
                )}
                {confirming_delete and (
                    <div className="flex gap-2">
                        <button onClick={confirm_delete} className="text-xs text-destructive hover:underline">
                            Delete
                        </button>
                        <button onClick={toggle_confirm} className="text-xs text-muted-foreground hover:underline">
                            Cancel
                        </button>
                    </div>
                )}
            </div>
        </div>
    );
}

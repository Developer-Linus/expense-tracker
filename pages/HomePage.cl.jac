import from "@jac/runtime" { Link, useNavigate, jacIsLoggedIn }

sv import from ..services.expenseService {
    CategorySummary, get_category_summaries, get_total_spending, get_total_budget
}

def:pub page() -> JsxElement {
    has categories: list[CategorySummary] = [];
    has total_spent: float = 0.0;
    has total_budget: float = 0.0;
    has loading: bool = True;
    has is_logged_in: bool = False;

    navigate = useNavigate();

    async can with entry {
        is_logged_in = jacIsLoggedIn();
        if is_logged_in {
            categories = get_category_summaries();
            total_spent = get_total_spending();
            total_budget = get_total_budget();
        }
        loading = False;
    }

    def go_to_dashboard(e: MouseEvent) -> None {
        navigate("/dashboard");
    }

    def go_to_login(e: MouseEvent) -> None {
        navigate("/login");
    }

    overall_percentage = (total_spent / total_budget * 100.0) if total_budget > 0 else 0.0;

    return (
        <div className="min-h-screen bg-background">
            <div className="relative overflow-hidden">
                <div className="absolute inset-0 bg-gradient-to-br from-primary/20 via-background to-background"></div>
                <div className="absolute top-20 left-10 w-72 h-72 bg-primary/10 rounded-full blur-3xl"></div>
                <div className="absolute bottom-10 right-10 w-96 h-96 bg-primary/5 rounded-full blur-3xl"></div>
                
                <div className="relative max-w-6xl mx-auto px-6 py-20">
                    <div className="text-center mb-16">
                        <div className="inline-flex items-center gap-2 px-4 py-2 bg-primary/10 rounded-full text-primary text-sm font-medium mb-6">
                            <span>{"💰"}</span>
                            <span>Smart Budget Management</span>
                        </div>
                        <h1 className="text-5xl md:text-7xl font-bold text-foreground mb-6 leading-tight">
                            Take Control of<br />
                            <span className="text-primary">Your Expenses</span>
                        </h1>
                        <p className="text-xl text-muted-foreground max-w-2xl mx-auto mb-10">
                            Set spending limits for each category, track every expense, and never go over budget again. Simple, powerful, and beautiful.
                        </p>
                        
                        <div className="flex flex-col sm:flex-row gap-4 justify-center">
                            {is_logged_in and (
                                <button onClick={go_to_dashboard} className="btn btn-primary text-lg px-8 py-4">
                                    {"Go to Dashboard →"}
                                </button>
                            )}
                            {not is_logged_in and (
                                <button onClick={go_to_login} className="btn btn-primary text-lg px-8 py-4">
                                    {"Get Started Free →"}
                                </button>
                            )}
                        </div>
                    </div>

                    {is_logged_in and not loading and total_budget > 0 and (
                        <div className="card p-8 max-w-4xl mx-auto">
                            <div className="flex items-center justify-between mb-6">
                                <h2 className="text-2xl font-bold text-foreground">Your Budget Overview</h2>
                                <span className={"text-lg font-semibold " + ("text-success" if overall_percentage < 80 else "text-destructive")}>
                                    {str(int(overall_percentage)) + "% used"}
                                </span>
                            </div>
                            
                            <div className="relative h-4 bg-muted rounded-full overflow-hidden mb-8">
                                <div 
                                    className={"h-full rounded-full transition-all duration-500 " + ("bg-success" if overall_percentage < 80 else "bg-destructive")}
                                    style={{"width": str(min(overall_percentage, 100)) + "%"}}
                                ></div>
                            </div>
                            
                            <div className="grid grid-cols-2 md:grid-cols-3 gap-6">
                                <div className="text-center p-4 bg-muted/50 rounded-xl">
                                    <p className="text-muted-foreground text-sm mb-1">Total Budget</p>
                                    <p className="text-2xl font-bold text-foreground">{"$" + str(int(total_budget))}</p>
                                </div>
                                <div className="text-center p-4 bg-muted/50 rounded-xl">
                                    <p className="text-muted-foreground text-sm mb-1">Total Spent</p>
                                    <p className="text-2xl font-bold text-primary">{"$" + str(int(total_spent))}</p>
                                </div>
                                <div className="text-center p-4 bg-muted/50 rounded-xl col-span-2 md:col-span-1">
                                    <p className="text-muted-foreground text-sm mb-1">Remaining</p>
                                    <p className="text-2xl font-bold text-success">{"$" + str(int(total_budget - total_spent))}</p>
                                </div>
                            </div>
                        </div>
                    )}
                </div>
            </div>

            <div className="max-w-6xl mx-auto px-6 py-20">
                <h2 className="text-3xl font-bold text-center text-foreground mb-4">Why Choose ExpenseTracker?</h2>
                <p className="text-muted-foreground text-center mb-12 max-w-2xl mx-auto">
                    Everything you need to manage your money wisely, all in one place.
                </p>
                
                <div className="grid md:grid-cols-3 gap-8">
                    <div className="card p-8 text-center hover:border-primary/50 transition-colors">
                        <div className="w-16 h-16 bg-primary/10 rounded-2xl flex items-center justify-center mx-auto mb-6">
                            <span className="text-3xl">{"📊"}</span>
                        </div>
                        <h3 className="text-xl font-bold text-foreground mb-3">Category Limits</h3>
                        <p className="text-muted-foreground">
                            Set maximum spending limits for each category. Get alerts when you are approaching your budget.
                        </p>
                    </div>
                    
                    <div className="card p-8 text-center hover:border-primary/50 transition-colors">
                        <div className="w-16 h-16 bg-primary/10 rounded-2xl flex items-center justify-center mx-auto mb-6">
                            <span className="text-3xl">{"📈"}</span>
                        </div>
                        <h3 className="text-xl font-bold text-foreground mb-3">Visual Progress</h3>
                        <p className="text-muted-foreground">
                            See your spending at a glance with beautiful progress bars and charts for each category.
                        </p>
                    </div>
                    
                    <div className="card p-8 text-center hover:border-primary/50 transition-colors">
                        <div className="w-16 h-16 bg-primary/10 rounded-2xl flex items-center justify-center mx-auto mb-6">
                            <span className="text-3xl">{"🎯"}</span>
                        </div>
                        <h3 className="text-xl font-bold text-foreground mb-3">Stay On Track</h3>
                        <p className="text-muted-foreground">
                            Track every expense, categorize spending, and achieve your financial goals effortlessly.
                        </p>
                    </div>
                </div>
            </div>

            <div className="max-w-6xl mx-auto px-6 py-20">
                <div className="card bg-gradient-to-r from-primary/10 to-primary/5 border-primary/20 p-12 text-center">
                    <h2 className="text-3xl font-bold text-foreground mb-4">Ready to Take Control?</h2>
                    <p className="text-muted-foreground mb-8 max-w-xl mx-auto">
                        Start tracking your expenses today and never worry about overspending again.
                    </p>
                    {is_logged_in and (
                        <button onClick={go_to_dashboard} className="btn btn-primary text-lg px-8 py-4">
                            Open Dashboard
                        </button>
                    )}
                    {not is_logged_in and (
                        <button onClick={go_to_login} className="btn btn-primary text-lg px-8 py-4">
                            {"Sign Up Now - It's Free"}
                        </button>
                    )}
                </div>
            </div>

            <footer className="border-t border-border py-8">
                <div className="max-w-6xl mx-auto px-6 text-center text-muted-foreground">
                    <p>{"💰 ExpenseTracker — Built with Jac"}</p>
                </div>
            </footer>
        </div>
    );
}

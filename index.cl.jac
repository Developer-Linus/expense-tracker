import ".styles.global.css";
import from .pages.LoginPage { page as LoginPage }
import from .pages.DashboardPage { page as DashboardPage }
import from .pages.HomePage { page as HomePage }
import from "@jac/runtime" { AuthGuard, Router, Routes, Route, Navigate, Outlet }

def:pub AuthGuardRoute() -> JsxElement {
    return <>{AuthGuard("/login")}<Outlet /></>;
}

def:pub ClientApp() -> JsxElement {
    return (
        <Router>
            <Routes>
                <Route path="/" element={<HomePage />} />
                <Route path="/login" element={<LoginPage />} />
                <Route element={<AuthGuardRoute />}>
                    <Route path="/dashboard" element={<DashboardPage />} />
                </Route>
            </Routes>
        </Router>
    );
}

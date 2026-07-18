package core.math;

/**
	Mathematical expression ADT — the core data type.
	Every expression is immutable and recursive.
**/
enum Expr {
	Num(value:Float);
	Var(name:String);
	Neg(e:Expr);
	Add(a:Expr, b:Expr);
	Sub(a:Expr, b:Expr);
	Mul(a:Expr, b:Expr);
	Div(a:Expr, b:Expr);
	Pow(base:Expr, exp:Expr);
	Sin(e:Expr);
	Cos(e:Expr);
	Tan(e:Expr);
	Log(e:Expr);
	Exp(e:Expr);
	Sqrt(e:Expr);
	Eq(left:Expr, right:Expr);
}

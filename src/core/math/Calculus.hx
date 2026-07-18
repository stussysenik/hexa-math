package core.math;

class Calculus {
	public static function diff(e:Expr, v:String):Null<Expr> {
		return Simplify.simplify(switch e {
			case Num(_): Num(0);
			case Var(n): if (n == v) Num(1) else Num(0);
			case Neg(a): Neg(diff(a, v));
			case Add(a, b): Add(diff(a, v), diff(b, v));
			case Sub(a, b): Sub(diff(a, v), diff(b, v));
			case Mul(a, b):
				Add(Mul(diff(a, v), b), Mul(a, diff(b, v)));
			case Div(a, b):
				Div(Sub(Mul(diff(a, v), b), Mul(a, diff(b, v))), Pow(b, Num(2)));
			case Pow(a, Num(n)):
				Mul(Mul(Num(n), Pow(a, Num(n - 1))), diff(a, v));
			case Sin(a): Mul(Cos(a), diff(a, v));
			case Cos(a): Mul(Neg(Sin(a)), diff(a, v));
			case Tan(a): Div(diff(a, v), Pow(Cos(a), Num(2)));
			case Log(a): Div(diff(a, v), a);
			case Exp(a): Mul(Exp(a), diff(a, v));
			case Sqrt(a):
				Div(diff(a, v), Mul(Num(2), Sqrt(a)));
			case Eq(_, _): null;
		});
	}

	public static function integrate(e:Expr, v:String):Null<Expr> {
		return Simplify.simplify(switch e {
			case Num(n): Mul(Num(n), Var(v));
			case Var(n):
				if (n == v) Mul(Num(0.5), Pow(Var(v), Num(2))) else Mul(Var(n), Var(v));
			case Neg(a): Neg(integrate(a, v));
			case Add(a, b): Add(integrate(a, v), integrate(b, v));
			case Sub(a, b): Sub(integrate(a, v), integrate(b, v));
			case Mul(Num(n), a): Mul(Num(n), integrate(a, v));
			case Pow(Var(n), Num(exp)):
				if (n == v && exp != -1)
					Div(Pow(Var(v), Num(exp + 1)), Num(exp + 1))
				else null;
			case Cos(Var(n)):
				if (n == v) Sin(Var(v)) else null;
			case Sin(Var(n)):
				if (n == v) Neg(Cos(Var(v))) else null;
			case Exp(Var(n)):
				if (n == v) Exp(Var(v)) else null;
			case Div(Num(1), Var(n)):
				if (n == v) Log(Var(v)) else null;
			default: null;
		});
	}
}

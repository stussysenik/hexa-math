package core.math;

class Print {
	public static function expr(e:Expr):String {
		return switch e {
			case Num(n):
				if (n == Math.floor(n)) Std.string(Std.int(n)) else Std.string(n);
			case Var(n): n;
			case Neg(a): "-" + maybeParen(a, "neg");
			case Add(a, b): expr(a) + " + " + expr(b);
			case Sub(a, b): expr(a) + " - " + maybeParen(b, "sub");
			case Mul(a, b): maybeParen(a, "mul") + " \\cdot " + maybeParen(b, "mul");
			case Div(a, b): "\\frac{" + expr(a) + "}{" + expr(b) + "}";
			case Pow(a, b): maybeParen(a, "pow") + "^{" + expr(b) + "}";
			case Sin(a): "\\sin(" + expr(a) + ")";
			case Cos(a): "\\cos(" + expr(a) + ")";
			case Tan(a): "\\tan(" + expr(a) + ")";
			case Log(a): "\\log(" + expr(a) + ")";
			case Exp(a): "e^{" + expr(a) + "}";
			case Sqrt(a): "\\sqrt{" + expr(a) + "}";
			case Eq(a, b): expr(a) + " = " + expr(b);
		}
	}

	static function maybeParen(e:Expr, ctx:String):String {
		return switch e {
			case Add(_, _) | Sub(_, _): "(" + expr(e) + ")";
			case Mul(_, _): ctx == "pow" || ctx == "mul" ? "(" + expr(e) + ")" : expr(e);
			case Num(n): expr(e);
			case Var(_): expr(e);
			default: expr(e);
		}
	}
}

package core.math;

typedef Rule = Expr->Null<Expr>;

class Rewrite {
	public static var rules:Array<Rule> = [];

	public static function addRule(r:Rule):Void {
		rules.push(r);
	}

	public static function normalize(e:Expr):Expr {
		var prev = e;
		while (true) {
			var next = applyAll(prev);
			if (exprEq(next, prev)) return next;
			prev = next;
		}
		return prev;
	}

	static function applyAll(e:Expr):Expr {
		final mapped = map(e, applyAll);
		for (rule in rules) {
			final r = rule(mapped);
			if (r != null) return r;
		}
		return mapped;
	}

	public static function map(e:Expr, f:Expr->Expr):Expr {
		return switch e {
			case Num(_) | Var(_): e;
			case Neg(a): Neg(f(a));
			case Add(a, b): Add(f(a), f(b));
			case Sub(a, b): Sub(f(a), f(b));
			case Mul(a, b): Mul(f(a), f(b));
			case Div(a, b): Div(f(a), f(b));
			case Pow(a, b): Pow(f(a), f(b));
			case Sin(a): Sin(f(a));
			case Cos(a): Cos(f(a));
			case Tan(a): Tan(f(a));
			case Log(a): Log(f(a));
			case Exp(a): Exp(f(a));
			case Sqrt(a): Sqrt(f(a));
			case Eq(a, b): Eq(f(a), f(b));
		}
	}

	public static function exprEq(a:Expr, b:Expr):Bool {
		return switch [a, b] {
			case [Num(x), Num(y)]: x == y;
			case [Var(x), Var(y)]: x == y;
			case [Neg(x), Neg(y)]: exprEq(x, y);
			case [Add(x1, y1), Add(x2, y2)]: exprEq(x1, x2) && exprEq(y1, y2);
			case [Sub(x1, y1), Sub(x2, y2)]: exprEq(x1, x2) && exprEq(y1, y2);
			case [Mul(x1, y1), Mul(x2, y2)]: exprEq(x1, x2) && exprEq(y1, y2);
			case [Div(x1, y1), Div(x2, y2)]: exprEq(x1, x2) && exprEq(y1, y2);
			case [Pow(x1, y1), Pow(x2, y2)]: exprEq(x1, x2) && exprEq(y1, y2);
			case [Sin(x), Sin(y)]: exprEq(x, y);
			case [Cos(x), Cos(y)]: exprEq(x, y);
			case [Tan(x), Tan(y)]: exprEq(x, y);
			case [Log(x), Log(y)]: exprEq(x, y);
			case [Exp(x), Exp(y)]: exprEq(x, y);
			case [Sqrt(x), Sqrt(y)]: exprEq(x, y);
			case [Eq(x1, y1), Eq(x2, y2)]: exprEq(x1, x2) && exprEq(y1, y2);
			default: false;
		}
	}
}

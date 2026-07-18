package core.math;

class Solve {
	public static function solve(eq:Expr):Null<Array<Expr>> {
		return switch eq {
			case Eq(lhs, rhs): solveEq(Simplify.simplify(Sub(lhs, rhs)));
			default: null;
		}
	}

	static function solveEq(expr:Expr):Null<Array<Expr>> {
		final vars = collectVars(expr);
		if (vars.length == 0) return null;
		final v = vars[0];
		final simplified = Simplify.simplify(expr);
		final linear = tryLinear(simplified, v);
		if (linear != null) return [linear];
		final quad = tryQuadratic(simplified, v);
		if (quad != null) return quad;
		return null;
	}

	static function collectVars(e:Expr):Array<String> {
		final out:Array<String> = [];
		function walk(ex:Expr):Void {
			switch ex {
				case Var(n):
					if (out.indexOf(n) < 0) out.push(n);
				case Neg(a) | Sin(a) | Cos(a) | Tan(a) | Log(a) | Exp(a) | Sqrt(a): walk(a);
				case Add(a, b) | Sub(a, b) | Mul(a, b) | Div(a, b) | Pow(a, b) | Eq(a, b):
					walk(a); walk(b);
				default:
			}
		}
		walk(e);
		return out;
	}

	static function tryLinear(expr:Expr, v:String):Null<Expr> {
		final e = Simplify.simplify(expr);
		final a = extractCoeff(e, v, 1);
		final b = extractCoeff(e, v, 0);
		if (a == null || Math.abs(a) < 1e-12) return null;
		if (b == null) return null;
		return Eq(Var(v), Simplify.simplify(Div(Num(-b), Num(a))));
	}

	static function tryQuadratic(expr:Expr, v:String):Null<Array<Expr>> {
		final e = Simplify.simplify(expr);
		final a = extractCoeff(e, v, 2);
		final b = extractCoeff(e, v, 1);
		final c = extractCoeff(e, v, 0);
		if (a == null || Math.abs(a) < 1e-12) return null;
		if (b == null || c == null) return null;
		final disc = b * b - 4 * a * c;
		if (disc < 0) return [];
		final sqrtD = Math.sqrt(disc);
		final x1 = Simplify.simplify(Div(Sub(Num(-b), Num(sqrtD)), Mul(Num(2), Num(a))));
		final x2 = Simplify.simplify(Div(Add(Num(-b), Num(sqrtD)), Mul(Num(2), Num(a))));
		return [Eq(Var(v), x1), Eq(Var(v), x2)];
	}

	static function extractCoeff(expr:Expr, v:String, deg:Int):Null<Float> {
		return switch expr {
			case Num(n): if (deg == 0) n else 0.0;
			case Var(n): if (n == v && deg == 1) 1.0 else 0.0;
			case Mul(Num(n), Var(nv)): if (nv == v && deg == 1) n else 0.0;
			case Mul(Var(nv), Num(n)): if (nv == v && deg == 1) n else 0.0;
			case Pow(Var(n), Num(e)):
				if (n == v) {
					final rounded = Math.round(e);
					if (rounded == deg) 1.0 else 0.0;
				} else 0.0;
			case Mul(Num(n), Pow(Var(nv), Num(e))):
				if (nv == v) {
					final rounded = Math.round(e);
					if (rounded == deg) n else 0.0;
				} else 0.0;
			case Add(a, b):
				final ca = extractCoeff(a, v, deg);
				final cb = extractCoeff(b, v, deg);
				if (ca == null || cb == null) null else ca + cb;
			case Sub(a, b):
				final ca = extractCoeff(a, v, deg);
				final cb = extractCoeff(b, v, deg);
				if (ca == null || cb == null) null else ca - cb;
			case Neg(a):
				final c = extractCoeff(a, v, deg);
				if (c == null) null else -c;
			default: 0.0;
		}
	}
}

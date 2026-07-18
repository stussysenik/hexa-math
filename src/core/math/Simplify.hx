package core.math;

class Simplify {
	static var initialized = false;

	public static function init():Void {
		if (initialized) return;
		initialized = true;
		Rewrite.rules = [
			constFold, identityElim, zeroElim, negElim,
			combineLikeTerms, distribute, flattenAssociative,
		];
	}

	public static function simplify(e:Expr):Expr {
		init();
		return Rewrite.normalize(e);
	}

	static function constFold(e:Expr):Null<Expr> {
		return switch e {
			case Add(Num(a), Num(b)): Num(a + b);
			case Sub(Num(a), Num(b)): Num(a - b);
			case Mul(Num(a), Num(b)): Num(a * b);
			case Div(Num(a), Num(b)): if (b != 0) Num(a / b) else null;
			case Pow(Num(a), Num(b)): Num(Math.pow(a, b));
			case Neg(Num(a)): Num(-a);
			default: null;
		}
	}

	static function identityElim(e:Expr):Null<Expr> {
		return switch e {
			case Add(a, Num(0)) | Add(Num(0), a): a;
			case Sub(a, Num(0)): a;
			case Sub(Num(0), a): Neg(a);
			case Mul(a, Num(1)) | Mul(Num(1), a): a;
			case Div(a, Num(1)): a;
			case Pow(a, Num(1)): a;
			case Pow(a, Num(0)): Num(1);
			case Mul(a, Num(-1)) | Mul(Num(-1), a): Neg(a);
			default: null;
		}
	}

	static function zeroElim(e:Expr):Null<Expr> {
		return switch e {
			case Mul(_, Num(0)) | Mul(Num(0), _): Num(0);
			case Div(Num(0), _): Num(0);
			default: null;
		}
	}

	static function negElim(e:Expr):Null<Expr> {
		return switch e {
			case Neg(Neg(a)): a;
			case Neg(Num(n)): Num(-n);
			default: null;
		}
	}

	static function combineLikeTerms(e:Expr):Null<Expr> {
		return switch e {
			case Add(Mul(n1, v1), Mul(n2, v2)):
				if (Rewrite.exprEq(v1, v2)) Mul(Num(nval(n1) + nval(n2)), v1) else null;
			case Add(v1, Mul(n2, v2)):
				if (Rewrite.exprEq(v1, v2)) Mul(Num(1 + nval(n2)), v1) else null;
			case Add(Mul(n1, v1), v2):
				if (Rewrite.exprEq(v1, v2)) Mul(Num(nval(n1) + 1), v1) else null;
			case Add(v1, v2):
				if (Rewrite.exprEq(v1, v2)) Mul(Num(2), v1) else null;
			default: null;
		}
	}

	static function nval(e:Expr):Float {
		return switch e { case Num(n): n; default: 0; }
	}

	static function distribute(e:Expr):Null<Expr> {
		return switch e {
			case Mul(Add(a, b), c) | Mul(c, Add(a, b)): Add(Mul(a, c), Mul(b, c));
			case Mul(Sub(a, b), c) | Mul(c, Sub(a, b)): Sub(Mul(a, c), Mul(b, c));
			default: null;
		}
	}

	static function flattenAssociative(e:Expr):Null<Expr> {
		return switch e {
			case Add(Add(a, b), c): Add(a, Add(b, c));
			case Mul(Mul(a, b), c): Mul(a, Mul(b, c));
			default: null;
		}
	}
}

package core.math;

enum Token {
	TNum(v:Float);
	TId(n:String);
	TPlus;	TMinus;	TMul;	TDiv;	TPow;
	TLParen; TRParen;
	TEquals;
	TNeg;
}

class Parser {
	static final FUNCS = ["sin", "cos", "tan", "log", "exp", "sqrt"];

	static function prec(op:Token):Int {
		return switch op {
			case TEquals: 1;
			case TPlus | TMinus: 2;
			case TMul | TDiv: 3;
			case TPow: 5;
			case TNeg: 6;
			default: 0;
		}
	}

	public static function parse(s:String):Null<Expr> {
		final t = tokenize(s);
		if (t == null) return null;
		final r = shuntingYard(t);
		if (r == null) return null;
		return build(r);
	}

	static function tokenize(s:String):Null<Array<Token>> {
		s = StringTools.trim(s);
		final out:Array<Token> = [];
		var i = 0;
		while (i < s.length) {
			final ch = s.charAt(i);
			if (ch == " " || ch == "\t") { i++; continue; }
			if (ch >= "0" && ch <= "9" || ch == ".") {
				var j = i;
				while (j < s.length) {
					final c = s.charAt(j);
					if (c >= "0" && c <= "9" || c == "." || c == "e" || c == "E") j++
					else break;
				}
				final n = Std.parseFloat(s.substr(i, j - i));
				if (Math.isNaN(n)) return null;
				out.push(TNum(n)); i = j; continue;
			}
			if (ch >= "a" && ch <= "z" || ch >= "A" && ch <= "Z" || ch == "_") {
				var j = i;
				while (j < s.length) {
					final c = s.charAt(j);
					if (c >= "a" && c <= "z" || c >= "A" && c <= "Z" || c >= "0" && c <= "9" || c == "_") j++
					else break;
				}
				out.push(TId(s.substr(i, j - i))); i = j; continue;
			}
			switch ch {
				case "+": out.push(TPlus);
				case "-":
					final unary = out.length == 0 || switch (out[out.length - 1]) {
						case TPlus | TMinus | TMul | TDiv | TPow | TLParen | TEquals: true;
						default: false;
					};
					out.push(unary ? TNeg : TMinus);
				case "*": out.push(TMul);
				case "/": out.push(TDiv);
				case "^": out.push(TPow);
				case "(": out.push(TLParen);
				case ")": out.push(TRParen);
				case "=": out.push(TEquals);
				default: return null;
			}
			i++;
		}
		final merged:Array<Token> = [];
		for (i in 0...out.length) {
			merged.push(out[i]);
			if (i + 1 < out.length && implicitMul(out[i], out[i + 1])) merged.push(TMul);
		}
		return merged;
	}

	static function implicitMul(a:Token, b:Token):Bool {
		return switch [a, b] {
			case [TNum(_) | TRParen, TId(_) | TLParen]: true;
			case [TId(_), TId(_) | TLParen | TNum(_)]: true;
			default: false;
		}
	}

	static function shuntingYard(tokens:Array<Token>):Null<Array<Token>> {
		final out:Array<Token> = [];
		final ops:Array<Token> = [];
		var i = 0;
		while (i < tokens.length) {
			final tok = tokens[i];
			switch tok {
				case TNum(_): out.push(tok);
				case TId(n):
					if (i + 1 < tokens.length && switch tokens[i + 1] { case TLParen: true; default: false; }) {
						ops.push(tok);
					} else {
						out.push(tok);
					}
				case TLParen: ops.push(tok);
				case TRParen:
					while (ops.length > 0) {
						switch ops.pop() {
							case TLParen: break;
							case t: out.push(t);
						}
					}
				case TEquals | TPlus | TMinus | TMul | TDiv | TPow | TNeg:
					final p = prec(tok);
					while (ops.length > 0) {
						final top = ops[ops.length - 1];
						final tp = prec(top);
						if (tp < p || tp == p && tok == TPow) break;
						out.push(ops.pop());
					}
					ops.push(tok);
			}
			i++;
		}
		while (ops.length > 0) out.push(ops.pop());
		return out;
	}

	static function build(rpn:Array<Token>):Null<Expr> {
		final s:Array<Expr> = [];
		for (tok in rpn) {
			switch tok {
				case TNum(v): s.push(Num(v));
				case TId(n):
					if (FUNCS.indexOf(n) >= 0) {
						if (s.length < 1) return null;
						final arg = s.pop();
						s.push(switch n {
							case "sin": Sin(arg);
							case "cos": Cos(arg);
							case "tan": Tan(arg);
							case "log": Log(arg);
							case "exp": Exp(arg);
							case "sqrt": Sqrt(arg);
							default: Var(n);
						});
					} else {
						s.push(Var(n));
					}
				case TPlus:	final b = s.pop(); final a = s.pop(); s.push(Add(a, b));
				case TMinus: final b = s.pop(); final a = s.pop(); s.push(Sub(a, b));
				case TMul: final b = s.pop(); final a = s.pop(); s.push(Mul(a, b));
				case TDiv: final b = s.pop(); final a = s.pop(); s.push(Div(a, b));
				case TPow: final b = s.pop(); final a = s.pop(); s.push(Pow(a, b));
				case TNeg: s.push(Neg(s.pop()));
				case TEquals: final b = s.pop(); final a = s.pop(); s.push(Eq(a, b));
				default:
			}
		}
		return s.length == 1 ? s[0] : null;
	}
}

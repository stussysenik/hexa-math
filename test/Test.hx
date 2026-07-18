package;

import core.math.*;
import core.math.Expr;

class Test {
	static function main() {
		var pass = 0;
		var fail = 0;

		function check(name:String, got:Expr, expected:Expr) {
			final sg = Simplify.simplify(got);
			final se = Simplify.simplify(expected);
			if (Rewrite.exprEq(sg, se)) {
				pass++;
			} else {
				fail++;
				Sys.println('FAIL: $name — got ${Print.expr(sg)} expected ${Print.expr(se)}');
			}
		}

		function checkSolve(name:String, problem:String, expectedSolutions:Array<String>) {
			final parsed = Parser.parse(problem);
			if (parsed == null) { fail++; Sys.println('FAIL: $name — parse failed'); return; }
			final sols = Solve.solve(parsed);
			if (sols == null) { fail++; Sys.println('FAIL: $name — solve returned null'); return; }
			if (sols.length != expectedSolutions.length) {
				fail++; Sys.println('FAIL: $name — expected ${expectedSolutions.length} solutions, got ${sols.length}');
				return;
			}
			for (i in 0...sols.length) {
				check('$name sol $i', sols[i], Parser.parse(expectedSolutions[i]));
			}
		}

		// --- Parser ---
		check("parse num", Parser.parse("3"), Num(3));
		check("parse add", Parser.parse("x+1"), Add(Var("x"), Num(1)));

		// --- Simplification ---
		check("const fold", Simplify.simplify(Parser.parse("2+3")), Num(5));
		check("const fold sub", Simplify.simplify(Sub(Num(7), Num(3))), Num(4));
		check("const fold mul", Simplify.simplify(Mul(Num(4), Num(5))), Num(20));
		check("const fold div", Simplify.simplify(Div(Num(10), Num(2))), Num(5));
		check("const fold pow", Simplify.simplify(Pow(Num(3), Num(2))), Num(9));
		check("identity mul", Simplify.simplify(Parser.parse("x*1")), Var("x"));
		check("identity add", Simplify.simplify(Parser.parse("x+0")), Var("x"));
		check("neg identity", Simplify.simplify(Parser.parse("--x")), Var("x"));
		check("zero mul", Simplify.simplify(Parser.parse("0*x")), Num(0));
		check("zero div", Simplify.simplify(Div(Num(0), Num(5))), Num(0));
		check("neg const", Simplify.simplify(Neg(Num(5))), Num(-5));

		// --- Implicit multiplication ---
		check("3x", Simplify.simplify(Parser.parse("3x")), Mul(Num(3), Var("x")));
		check("x2", Simplify.simplify(Parser.parse("x2")), Mul(Var("x"), Num(2)));

		// --- Distribution ---
		check("2(x+3)", Simplify.simplify(Parser.parse("2(x+3)")), Add(Mul(Num(2), Var("x")), Num(6)));

		// --- Equation solving ---
		checkSolve("2x+3=7", "2x+3=7", ["x=2"]);
		checkSolve("x-5=0", "x-5=0", ["x=5"]);
		checkSolve("3x=12", "3x=12", ["x=4"]);
		checkSolve("x+2=0", "x+2=0", ["x=-2"]);

		// --- Quadratic ---
		checkSolve("x^2-5x+6=0", "x^2-5x+6=0", ["x=2", "x=3"]);

		// --- Full Verify flow ---
		final result = Verify.solveSteps("2x+3=7");
		if (result == null) { fail++; Sys.println('FAIL: solveSteps returned null'); }
		else {
			pass++;
			Sys.println('  solveSteps steps: ${result.steps.length}');
			for (s in result.steps) {
				Sys.println('    [${s.verified ? "OK" : "??"}] ${s.label}: ${s.latex}');
			}
		}

		Sys.println('Tests: ${pass + fail}  Pass: $pass  Fail: $fail');
		if (fail > 0) Sys.exit(1);
	}
}

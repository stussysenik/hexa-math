package core.math;

enum SolveStatus {
	Idle;
	Solving;
	Solved(result:SolveResult);
	Error(message:String);
}

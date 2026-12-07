extends RefCounted
class_name GameProgress

const READABLE_STRINGS: Dictionary[GameProgress.PROGRESS, String] = {
	GameProgress.PROGRESS.CONTINUE: "Game is not over yet you dummy",
	GameProgress.PROGRESS.WHITE_WIN_BY_CHECKMATE: "White win by checkmate",
	GameProgress.PROGRESS.BLACK_WIN_BY_CHECKMATE: "Black win by checkmate",
	GameProgress.PROGRESS.WHITE_WIN_ON_TIME: "White win on time",
	GameProgress.PROGRESS.STALEMATE: "Draw by Stalemate",
	GameProgress.PROGRESS.DRAW_BY_AGREEMENT: "Draw by agreement",
	GameProgress.PROGRESS.WHITE_WIN_BY_RESIGNATION: "White win, black resigned",
	GameProgress.PROGRESS.BLACK_WIN_BY_RESIGNATION: "Black win, white resigned",
	GameProgress.PROGRESS.ABORTED: "Game Aborted"
	
}

enum PROGRESS {
	CONTINUE,
	WHITE_WIN_BY_CHECKMATE,
	BLACK_WIN_BY_CHECKMATE,
	WHITE_WIN_ON_TIME,
	BLACK_WIN_ON_TIME,
	STALEMATE,
	DRAW_BY_AGREEMENT,
	WHITE_WIN_BY_RESIGNATION,
	BLACK_WIN_BY_RESIGNATION,
	ABORTED
}

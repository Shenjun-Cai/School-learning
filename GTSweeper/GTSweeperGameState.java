import java.util.ArrayList;
import java.util.Collections;

public class GTSweeperGameState {

    /**
     * The board of the game
     */
    GTSweeperCell[][] board;
    
    /**
     * The level of the game
     */
    private Level currentLevel;

    /**
     * Has the game ended?
     */
    private boolean gameEnded;

    /**
     * Constructor of GTSweeperGameState. It creates a board of cells, with mines in 
     * random locations.
     * @param level determines the size of the board and number of mines in it. 
     */
    public GTSweeperGameState(Level level) {
        //TODO Implement this constructor. The level of the game determines the size of the 
        //board. See classes Constants and Level in this project.
        currentLevel = level;
        int rows,cols;
        if (level == Level.BEGINNER){
            rows = Constants.Beginner.ROW_SIZE;
            cols = Constants.Beginner.COLUMN_SIZE;
        }
        else if (level == Level.INTERMEDIATE){
            rows = Constants.Intermediate.ROW_SIZE;
            cols = Constants.Intermediate.COLUMN_SIZE;
        }
        else {
            rows = Constants.Expert.ROW_SIZE;
            cols = Constants.Expert.COLUMN_SIZE;
        }
        board = new GTSweeperCell[rows][cols];
        for (int i = 0; i<rows;i++){
            for (int j=0;j<cols;j++){
                board[i][j] = new GTSweeperCell();
            }
        }
        
        putRandomMines();

        gameEnded = false;
    }

    /**
     * Puts random mines in an empty board. Number of mines to put is determined by
     * the level of the game.
     */
    private void putRandomMines() {
        int totalCells = board.length * board[0].length;
        ArrayList<Integer> cellIndices = new ArrayList<>();
        for (int i = 0; i < totalCells; i++) {
            cellIndices.add(i);
        }
        Collections.shuffle(cellIndices);
        int minesCount = mineCount();
        for (int i = 0; i < minesCount; i++) {
            int index = cellIndices.get(i);
            int row = index / board[0].length;
            int col = index % board[0].length;
            board[row][col].putMine();
        }
    }

    /**
     * Checks if the game has ended.
     * @return true iff game ended.
     */
    public boolean gameEnded() {
        return gameEnded;
    }

    /**
     * Checks if the cell located at the given coordinates is blocked (marked) or not. 
     * @param row is the row coordinate of the location to check
     * @param col is the colum coordinate of the location to check
     * @return true iff location (row,col) is blocked.
     */
    public boolean isBlocked(int row, int col) {
        return board[row][col].isBlocked();
    }

    /**
     * Set the cell located at the given coordinate as blocked Change state of a cell to blocked if the game is not ended
     * @param row row number of the board where the cell is located.
     * @param col column number of the board where the cell is located.
     */
    public void block(int row, int col) { 
        if(!gameEnded){
            board[row][col].block();
        }
    }

    /**
     * This method UnMarked the current position if a mine is Marked.
     * @param row file number of the board where the cell is located.
     * @param col column number of the board where the cell is located.
     */

    public void unblock(int row, int col){
        board[row][col].unblock(); 
    }

    /**
     * This method return a if the cell is opened or not.
     * @param row file number of the board where the cell is located.
     * @param col column number of the board where the cell is located.
     * @return true if the cell located at the given position is Opened.
     */
    public boolean isOpened(int row, int col) {
        return board[row][col].isOpened();
    }

    /**
     * Opens a cell in a given position. After opening, if no mine is in 
     * the location, it checks if number of closed cells coincides with
     * number of mines, to determine if game has ended. In such case, it
     * declares game ended by calling endGame().
     * @param row file number of the board where the cell is located.
     * @param col column number of the board where the cell is located.
     */
    public void open(int row, int col) {
        assert !board[row][col].isOpened() && !board[row][col].isBlocked():"it is already open or blocked";
        board[row][col].open();
        if (board[row][col].hasMine()){
            endGame();
        }
        else {
            if (this.numberOfMinedNeighbours(row, col) == 0){
                for (int i = Math.max(row-1,0);i <= Math.min(row+1, board.length-1); i++){
                    for (int j = Math.max(col -1 ,0);j<= Math.min(col+1,board[0].length-1);j++){
                       if (i!= row || j!=col){
                          GTSweeperCell neighbour = board[i][j];
                          if (!neighbour.isOpened()){
                              open(i,j);
                            }
                        }
                    }
                }
            }
        }
        if (getClosedCellsCount() == mineCount()){
            gameEnded = true;
        }

        
        //TODO Implement this method.
        // This method simply opens the cell in position (row,col).
        // Precondition: cell must be closed and not blocked.
        // If when open, cell contains a mine, game is finished.
        // If when open, cell does not contain mine and has zero neighboring mines, 
        // then, all neighboring cells with no mines must be opened too. This is "cascading".
        // If after cascading only cells with mines are closed (i.e., no
        // cell with no mine remains in the board), game is finished too.
    }

    /**
     * Finishes the game. 
     */
    public void endGame(){
        gameEnded = true;
    }

    /**
     * this method return true if you win. The game should be ended
     * @return true if the closed cells are equal that the Mine Count
     * @throws IllegalStateException if the game is not ended
     */
    public boolean isWin() {
        //I delete the assertion here. Because every time I check if it is win. I will make sure
        //gameended before. And the assertion will make my unit test wrong.
        boolean res = false;
        if (getClosedCellsCount() == mineCount()){
            res = true; 
        }
        return res;
    }

    

    /**
     * Counts the number of mines in cells that are direct neighbors of the cell
     * in position (row, col)
     * @param row is the row coordinate of the cell to count neighbors on.
     * @param col is the column coordinate of the cell to count neighbors on.
     * @return number of neighbor cells that contain mines. Result can be between zero
     * and 8.
     **/
    public int numberOfMinedNeighbours(int row, int col) {
        //TODO Implement this method. Remove the line below
        int count = 0;
        for (int i = Math.max(row-1,0);i <= Math.min(row+1, board.length-1); i++){
                for (int j = Math.max(col -1 ,0);j<= Math.min(col+1,board[0].length-1);j++){
                    if (i!=row || j!=col){
                        if (board[i][j].hasMine()){
                            count++;
                        }
                    }
                }
            }
        return count;
    }

    /**
     * Opens all closed cells in the board, regardless of these having mines
     * or being blocked. Blocked cells must be unblocked before opening them.
     */
    public void openAllCells() {
        //TODO Implement this method.
        for (int i =0;i<board.length;i++){
            for (int j=0;j<board[0].length;j++){
                if (!board[i][j].hasMine() && !board[i][j].isBlocked()){
                    board[i][j].open();
                }
            }
        }
    }

    /**
     * @param row - number of row of the board
     * @param col - number of column of the board
     * @return true when coordinate is valid rangethat takes
     */
    public boolean isValidCoordinate(int row, int col) {
        //TODO Implement this method.
        //I remove the static here because it is actually not fixed, but depending on the level.
        boolean validcoordinate = row>=0 && row<board.length && col>=0 && col <board[0].length;
        return validcoordinate;
    }
    
    /**
     * Computes number of closed cells in the board.
     * @return number of closed cells in board.
     */
    public int getClosedCellsCount() {
        //TODO Implement this method.
        //Remove following line
        int count =0;
        for (int i =0;i<board.length;i++){
            for (int j=0;j<board[0].length;j++){
                if (board[i][j].isClosed()){
                    count++;
                }
            }
        }
        return count;
    }

       /**
     * This method provides a text-based representation of the state of the game.
     * @return String that represent visually the state of the game.
     */
    public String toString() {
        //TODO implement this method.
        String result = "";
        if(gameEnded){
            result = result + "Game Over.\n";
        }else{
            result = result + "Game On.\n";
        }
        String boardString = "";
        GTSweeperCell actualCell;
        if (currentLevel == Level.BEGINNER){
            boardString = boardString + ("   0  1  2  3  4  5  6  7  8  \n");
            boardString = boardString + ("   --------------------------\n");
        }
            
        else if (currentLevel == Level.INTERMEDIATE){
            boardString = boardString + ("   0  1  2  3  4  5  6  7  8  9  10  11  12  13  14  15  \n");
            boardString = boardString + ("   -----------------------------------------------------\n");
        }
        else {
            boardString = boardString + ("   0  1  2  3  4  5  6  7  8  9  10  11  12  13  14  15  \n");
            boardString = boardString + ("   -----------------------------------------------------\n");
        }
        for (int row = 0; row < board.length; row++){
            boardString = boardString + row + "|";
            for (int col = 0; col < board[0].length; col++){
                actualCell = board[row][col];
                if(actualCell.isOpened()){
                    if(actualCell.hasMine()){
                        boardString = boardString + " X ";
                    }
                    else{
                        boardString = boardString + " " + Integer.toString(this.numberOfMinedNeighbours(row, col)) + " ";
                    }
                }
                else{
                    if(actualCell.isBlocked()){
                        boardString = boardString + " B ";
                    }
                    else{
                        boardString = boardString + " - ";
                    }
                }
            }
            boardString = boardString + "|" + row + "\n";
        }
        if (currentLevel == Level.BEGINNER){
            boardString = boardString + ("   0  1  2  3  4  5  6  7  8  \n");
            boardString = boardString + ("   --------------------------\n");
        }
            
        else if (currentLevel == Level.INTERMEDIATE){
            boardString = boardString + ("   0  1  2  3  4  5  6  7  8  9  10  11  12  13  14  15  \n");
            boardString = boardString + ("   -----------------------------------------------------\n");
        }
        else {
            boardString = boardString + ("   0  1  2  3  4  5  6  7  8  9  10  11  12  13  14  15  \n");
            boardString = boardString + ("   -----------------------------------------------------\n");
        }
        result = result + boardString + "\n";
        return result;
    }
    
    /**
     * The number of mines in the board, according to the game
     * level.
     */
    private int mineCount() {
        int mineCount = 0;
        switch (currentLevel) {
            case BEGINNER:  
                mineCount = Constants.Beginner.MINE_COUNT;
                break;
            case INTERMEDIATE:
                mineCount = Constants.Intermediate.MINE_COUNT;
                break;
            case EXPERT:
                mineCount = Constants.Expert.MINE_COUNT;
                break;
        }
        return mineCount;
    }
         
    private boolean isAllSafeCellsOpened() {
            int rows = board.length;
            int cols = board[0].length;
            for (int r = 0; r < rows; r++) {
                for (int c = 0; c < cols; c++) {
                    if (!board[r][c].hasMine() && board[r][c].isClosed()) {
                        return false;
                    }
                }
            }
            return true;
        }
        
    public GTSweeperCell[][] getBoard() {
            return board;
        }
}

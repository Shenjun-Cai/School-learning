/**
 * GTSweeperCell represents cells of a MineSweeper game. A cell can contain a mine
 * or be empty. It can be opened or closed (opening the cell exposes it, and if contains a
 * mine, causes the game to end). A cell can be blocked to avoid accidentally opening it.
 * 
 * @author Nazareno Aguirre
 * @version 0.1
 */
public class GTSweeperCell {

    /**
     * Is the cell blocked? A blocked cell is a closed cell, that cannot be opened.
     */
    private boolean isBlocked;
    
    /**
     * Does the cell contain a mine? A cell with a mine will finish the game when opened.
     */
    private boolean hasMine;
    
    /**
     * Is the cell opened? 
     */
    private boolean isOpened;

    /**
     * GTSweeperCell constructor. 
     * Creates a cell that is closed, unblocked and without a mine. 
     */
    public GTSweeperCell() {
        this.isBlocked = false;
        this.hasMine = false;
        this.isOpened = false;
    }

    /**
     * @return true iff cell is blocked
     */
    public boolean isBlocked() {
        return this.isBlocked;
    }

    /**
     * @return true iff cell is closed
     */
    public boolean isClosed() {
        return !this.isOpened;
    }

    /**
     * @return true iff cell is opened
     */
    public boolean isOpened() {
        return this.isOpened;
    }

    /**
     * @return true iff cell has a mine
     */
    public boolean hasMine() {
        return this.hasMine;
    }

    /*
     * Puts a mine in a cell. Cell cannot have already a mine nor be opened.
     */
    public void putMine() {
        assert !this.hasMine() && !this.isOpened(): "Can't put mine while the cell is open or already have a mine ";
        this.hasMine = true;
    }

    /**
     * Opens a cell. A cell can be opened if the cell is closed and not blocked.
     */
    public void open() {
        //TODO implement this method, including a precondition check.
        assert this.isClosed() && !this.isBlocked() :"Can't open while the cell is not closed or blocked";
        this.isOpened = true;
    }

    /**
     * Blocks an unblocked closed cell. 
     */
    public void block() {
        //TODO implement this method, including a precondition check.
         assert !this.isBlocked():"Can't block while the cell is blocked already";
        this.isBlocked = true;
    }

    /** 
     *  Unblocks a blocked cell.
     */
    public void unblock() {
        //TODO implement this method, including a precondition check.
        assert this.isBlocked():"Can't unblock while the cell is unblocked already";
        this.isBlocked = false;
    }
}
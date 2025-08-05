import javax.swing.*;
import java.awt.*;
import java.awt.event.MouseAdapter;
import java.awt.event.MouseEvent;
import java.util.ArrayList;
import java.util.Collections;

public class GTSweeper extends JFrame {

    private JPanel boardPanel;            
    private JButton[][] buttons;          
    private GTSweeperGameState gameState; 
    private Image flagImage;              

    
    private final int cellSize = 50;

    /**
     * Constructor
     */
    public GTSweeper() {
        super("GTSweeper");

        gameState = new GTSweeperGameState(Level.BEGINNER);

        // load the Chinese flag.
        loadFlagImage();

        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);

        setJMenuBar(createMenuBar());

        boardPanel = new JPanel();
        rebuildBoard(Level.BEGINNER);

        add(boardPanel, BorderLayout.CENTER);

        pack();
        setLocationRelativeTo(null);
        setVisible(true);
    }

    /**
     * upload the Chinese flag，if failed ，then use “🚩”
     */
    private void loadFlagImage() {
        try {
            ImageIcon icon = new ImageIcon(getClass().getResource("/flag.png"));
            flagImage = icon.getImage().getScaledInstance(cellSize - 10, cellSize - 10, Image.SCALE_SMOOTH);
        } catch (Exception e) {
            System.err.println("Cannot find the Chinese flag, use “🚩”");
            flagImage = null;
        }
    }

    /**
     * create the menubar to choose level.
     */
    private JMenuBar createMenuBar() {
        JMenuBar menuBar = new JMenuBar();
        JMenu menu = new JMenu("Level");

        JMenuItem beginnerItem = new JMenuItem("Beginner");
        JMenuItem intermediateItem = new JMenuItem("Intermediate");
        JMenuItem expertItem = new JMenuItem("Expert");

        beginnerItem.addActionListener(e -> startNewGame(Level.BEGINNER));
        intermediateItem.addActionListener(e -> startNewGame(Level.INTERMEDIATE));
        expertItem.addActionListener(e -> startNewGame(Level.EXPERT));

        menu.add(beginnerItem);
        menu.add(intermediateItem);
        menu.add(expertItem);
        menuBar.add(menu);
        return menuBar;
    }

    /**
     * start a new game.
     */
    private void startNewGame(Level level) {
        gameState = new GTSweeperGameState(level);
        rebuildBoard(level);
    }

    /**
     * update board according to the level.
     */
    private void rebuildBoard(Level level) {
        boardPanel.removeAll();

        int rows = gameState.getBoard().length;
        int cols = gameState.getBoard()[0].length;
        boardPanel.setLayout(new GridLayout(rows, cols, 2, 2));

        buttons = new JButton[rows][cols];

        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                buttons[r][c] = new JButton();
                buttons[r][c].setPreferredSize(new Dimension(cellSize, cellSize));

                final int row = r;
                final int col = c;

                buttons[r][c].addMouseListener(new MouseAdapter() {
                    @Override
                    public void mousePressed(MouseEvent e) {
                        if (!gameState.gameEnded()) {
                            if (SwingUtilities.isLeftMouseButton(e)) {
                                // left to open
                                gameState.open(row, col);
                                updateBoard();
                                checkGameStatus();
                            } else if (SwingUtilities.isRightMouseButton(e)) {
                                // right click to block/unblock
                                if (gameState.isBlocked(row, col)) {
                                    gameState.unblock(row, col);
                                } else {
                                    gameState.block(row, col);
                                }
                                updateBoard();
                            }
                        }
                    }
                });

                boardPanel.add(buttons[r][c]);
            }
        }

        updateBoard();
        pack();
    }
    
    private void updateBoard() {
        GTSweeperCell[][] board = gameState.getBoard();
        int rows = board.length;
        int cols = board[0].length;

        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                JButton btn = buttons[r][c];
                GTSweeperCell cell = board[r][c];

                btn.setEnabled(!gameState.gameEnded());

                if (cell.isOpened()) {
                    if (cell.hasMine()) {
                        btn.setBackground(Color.RED);
                        btn.setForeground(Color.WHITE);
                        btn.setText("M"); //Mine
                        btn.setIcon(null);
                    } else {
                        int minesAround = gameState.numberOfMinedNeighbours(r, c);
                        btn.setBackground(Color.WHITE);
                        btn.setIcon(null);
                        if (minesAround > 0) {
                            btn.setFont(new Font("Arial", Font.BOLD, 14));
                            btn.setForeground(getNumberColor(minesAround));
                            btn.setText(String.valueOf(minesAround));
                        } else {
                            btn.setText("");
                        }
                    }
                } else {
                    if (cell.isBlocked()) {
                        btn.setBackground(Color.ORANGE);
                        if (flagImage != null) {
                            btn.setIcon(new ImageIcon(flagImage));
                            btn.setText("");
                        } else {
                            btn.setIcon(null);
                            btn.setFont(new Font("Arial", Font.BOLD, 14));
                            btn.setText("\uD83D\uDEA9"); // 🚩
                        }
                    } else {
                        btn.setBackground(Color.LIGHT_GRAY);
                        btn.setIcon(null);
                        btn.setText("");
                    }
                }
            }
        }
    }

    /**
     * check the game status, if it is ended, then show dialogs.
     */
    private void checkGameStatus() {
        if (gameState.gameEnded()) {
            if (gameState.isWin()) {
                JOptionPane.showMessageDialog(this, "Congratulation! You win!", "Game is over", JOptionPane.INFORMATION_MESSAGE);
            } else {
                JOptionPane.showMessageDialog(this, "Sorry, you lose!", "Game is over", JOptionPane.ERROR_MESSAGE);
            }
            // show all the mines
            revealAllMines();
            updateBoard();
        }
    }

    /**
     * Show all the mines
     */
    private void revealAllMines() {
        GTSweeperCell[][] board = gameState.getBoard();
        for (int r = 0; r < board.length; r++) {
            for (int c = 0; c < board[0].length; c++) {
                if (board[r][c].hasMine() && board[r][c].isClosed()) {
                    board[r][c].open();
                }
            }
        }
    }

    /**
     * return different colors
     */
    private Color getNumberColor(int minesCount) {
        switch (minesCount) {
            case 1:
                return Color.BLUE;
            case 2:
                return new Color(0, 128, 0);   // dark green
            case 3:
                return Color.RED;
            case 4:
                return new Color(128, 0, 128); // purple
            case 5:
                return new Color(128, 0, 0);   // dark red
            case 6:
                return Color.CYAN;
            case 7:
                return Color.BLACK;
            case 8:
                return Color.GRAY;
            default:
                return Color.DARK_GRAY;
        }
    }

    /**
     * main function to begin the game
     */
    public static void main(String[] args) {
        try {
            UIManager.setLookAndFeel(UIManager.getSystemLookAndFeelClassName());
        } catch (Exception e) {
            e.printStackTrace();
        }
        SwingUtilities.invokeLater(() -> new GTSweeper());
    }
}

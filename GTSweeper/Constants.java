/**
 * Class Constants contains the grid size and number of mines of the three
 * game levels: Beginner, Intermediate and Expert. Classes requiring these
 * values can statically import this class.
 */
public class Constants
{
    /**
     * Constants for board dimension and mine count in beginner mode.
     */
    public class Beginner {

        /**
         * Number of rows in the game
         */
        public static final int ROW_SIZE = 9;

        /**
         * Number of columns in the game
         */
        public static final int COLUMN_SIZE = 9;

        /**
         * Number of mines
         */
        public static final int MINE_COUNT = 10;

    }

    /**
     * Constants for board dimension and mine count in intermediate mode.
     */
    public class Intermediate {

        /**
         * Number of rows in the game
         */
        public static final int ROW_SIZE = 16;

        /**
         * Number of columns in the game
         */
        public static final int COLUMN_SIZE = 16;

        /**
         * Number of mines
         */
        public static final int MINE_COUNT = 40;

    }

    /**
     * Constants for board dimension and mine count in expert mode.
     */
    public class Expert {

        /**
         * Number of rows in the game
         */
        public static final int ROW_SIZE = 16;

        /**
         * Number of columns in the game
         */
        public static final int COLUMN_SIZE = 30;

        /**
         * Number of mines
         */
        public static final int MINE_COUNT = 99;

    }
}

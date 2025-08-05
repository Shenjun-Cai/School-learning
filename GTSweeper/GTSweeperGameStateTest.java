
import static org.junit.jupiter.api.Assertions.*;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

public class GTSweeperGameStateTest
{
    @Test
    public void TestLevel()
    {
        GTSweeperGameState gTSweepe1 = new GTSweeperGameState(Level.BEGINNER);
        assertEquals(81, gTSweepe1.getClosedCellsCount());
        GTSweeperGameState gTSweepe2 = new GTSweeperGameState(Level.INTERMEDIATE);
        assertEquals(256, gTSweepe2.getClosedCellsCount());
        GTSweeperGameState gTSweepe3 = new GTSweeperGameState(Level.EXPERT);
        assertEquals(480, gTSweepe3.getClosedCellsCount());
    }

    @Test
    public void TestMethod()
    {
        GTSweeperGameState gTSweepe1 = new GTSweeperGameState(Level.BEGINNER);
        assertEquals(false, gTSweepe1.isValidCoordinate(10, 10));
        gTSweepe1.block(1, 1);
        gTSweepe1.unblock(1, 1);
        assertEquals(false, gTSweepe1.gameEnded());
        assertEquals(81, gTSweepe1.getClosedCellsCount());
        assertEquals(false, gTSweepe1.isBlocked(0, 0));
        gTSweepe1.block(0, 0);
        assertEquals(true, gTSweepe1.isBlocked(0, 0));
        gTSweepe1.unblock(0, 0);
        gTSweepe1.numberOfMinedNeighbours(0, 0);
        gTSweepe1.open(0, 0);
        assertEquals(true, gTSweepe1.isOpened(0, 0));
        gTSweepe1.toString();
        assertEquals(false, gTSweepe1.isWin());
    }
}



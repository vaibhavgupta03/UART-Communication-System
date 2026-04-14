library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_top is
    Port (
        clk     : in  STD_LOGIC;              -- 100 MHz clock
        btn     : in  STD_LOGIC;              -- reset button
        sw      : in  STD_LOGIC_VECTOR(7 downto 0); -- input data
        tx      : out STD_LOGIC;              -- UART TX
        led     : out STD_LOGIC_VECTOR(7 downto 0)  -- output LEDs
    );
end uart_top;

architecture Behavioral of uart_top is

    signal reset      : STD_LOGIC;
    signal tx_start   : STD_LOGIC;
    signal tx_done    : STD_LOGIC;
    signal rx_done    : STD_LOGIC;
    signal dataout    : STD_LOGIC_VECTOR(7 downto 0);
    signal tick       : STD_LOGIC;
    signal tx_line    : STD_LOGIC;

begin

    --------------------------------------------------------------------
    -- Reset (active high)
    --------------------------------------------------------------------
    reset <= btn;

    --------------------------------------------------------------------
    -- Baud Rate Generator
    --------------------------------------------------------------------
    baud_inst : entity work.baudRateGenerator
        port map (
            clk  => clk,
            tick => tick
        );

    --------------------------------------------------------------------
    -- Transmitter
    --------------------------------------------------------------------
    tx_inst : entity work.transmitter
        port map (
            clk      => clk,
            reset    => reset,
            tx_start => tx_start,
            datain   => sw,
            tx       => tx_line,
            tx_done  => tx_done,
            s_tick   => tick
        );

    --------------------------------------------------------------------
    -- Receiver (Loopback: TX → RX)
    --------------------------------------------------------------------
    rx_inst : entity work.receiver
        port map (
            clk      => clk,
            reset    => reset,
            rx       => tx_line,   -- loopback connection
            rx_done  => rx_done,
            dataout  => dataout,
            s_tick   => tick
        );

    --------------------------------------------------------------------
    -- Output connections
    --------------------------------------------------------------------
    tx  <= tx_line;      -- send to UART pin
    led <= dataout;      -- show received data

    --------------------------------------------------------------------
    -- Simple TX trigger logic
    --------------------------------------------------------------------
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                tx_start <= '0';
            elsif tx_done = '1' then
                tx_start <= '1';   -- send again after completion
            else
                tx_start <= '0';
            end if;
        end if;
    end process;

end Behavioral;
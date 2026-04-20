library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_top is
    Port (
        clk     : in  STD_LOGIC;              
        btn     : in  STD_LOGIC;              -- reset button
        sw      : in  STD_LOGIC_VECTOR(3 downto 0); -- input data
        tx      : out STD_LOGIC;              -- UART TX
		  led     : out STD_LOGIC_VECTOR(4 downto 0)  -- output LEDs
    );
end uart_top;

architecture Behavioral of uart_top is

    signal reset      : STD_LOGIC;
    signal tx_start   : STD_LOGIC;
    signal tx_done    : STD_LOGIC;
    signal rx_done    : STD_LOGIC;
    signal dataout    : STD_LOGIC_VECTOR(3 downto 0);
    signal tick       : STD_LOGIC;
    signal tx_line    : STD_LOGIC;
	 
	 signal sec_count : unsigned(26 downto 0) := (others => '0'); -- for ~1 sec
		signal one_sec_tick : std_logic := '0';
		
		signal led_data_reg : std_logic_vector(3 downto 0) := (others => '0');
signal rx_done_reg  : std_logic := '0';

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
		
		process(clk)
begin
    if rising_edge(clk) then
        if reset = '1' then
            sec_count <= (others => '0');
            one_sec_tick <= '0';
        elsif sec_count = 100000000 - 1 then  -- 1 sec
            sec_count <= (others => '0');
            one_sec_tick <= '1';
        else
            sec_count <= sec_count + 1;
            one_sec_tick <= '0';
        end if;
    end if;
end process;
		
    --------------------------------------------------------------------
    -- Output connections
    --------------------------------------------------------------------
    tx  <= tx_line;      -- send to UART pin
    led(4 downto 1) <= led_data_reg;
led(0) <= rx_done_reg;
    --------------------------------------------------------------------
    -- Simple TX trigger logic
    --------------------------------------------------------------------
    process(clk)
begin
    if rising_edge(clk) then
        if reset = '1' then
            tx_start <= '1';  -- start immediately after reset
        elsif tx_done = '1' then
            tx_start <= '1';  -- retransmit
        else
            tx_start <= '0';
        end if;
    end if;
end process;

process(clk)
begin
    if rising_edge(clk) then
        if reset = '1' then
            led_data_reg <= (others => '0');
            rx_done_reg  <= '0';

        elsif rx_done = '1' then
            led_data_reg <= dataout;   -- capture data
            rx_done_reg  <= '1';       -- latch done

        elsif one_sec_tick = '1' then
            rx_done_reg <= '0';        -- turn OFF after 1 sec
        end if;
    end if;
end process;

end Behavioral;
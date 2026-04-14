library IEEE;

use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity uart_tb is
end uart_tb;

architecture Behavioral of uart_tb is


    component receiver
        Port ( 
            clk      : in  STD_LOGIC;
            reset    : in  STD_LOGIC;
            rx       : in  STD_LOGIC;
            rx_done  : out STD_LOGIC;
            dataout  : out STD_LOGIC_VECTOR(7 downto 0);
            s_tick : in STD_LOGIC
        );
    end component;

    component transmitter
        Port (
            clk      : in  STD_LOGIC;
            reset    : in  STD_LOGIC;
            tx_start : in  STD_LOGIC;
            datain   : in  STD_LOGIC_VECTOR(7 downto 0);
            tx       : out STD_LOGIC;
            tx_done  : out STD_LOGIC;
            s_tick : in STD_LOGIC
        );
    end component;


    signal clk      : STD_LOGIC := '0';
    signal reset    : STD_LOGIC := '1';

    signal tx_start : STD_LOGIC := '0';
    signal tx_done  : STD_LOGIC;
    signal tx       : STD_LOGIC;

    signal rx_done  : STD_LOGIC;
    signal dataout  : STD_LOGIC_VECTOR(7 downto 0);

  
    signal shared_tick : STD_LOGIC;

    constant clk_period : time := 20 ns;

 

begin
    clk_process : process
    begin
        while true loop
            clk <= '0';
            wait for clk_period/2;
            clk <= '1';
            wait for clk_period/2;
        end loop;
    end process;

 baud_gen : entity work.baudRateGenerator
    port map (
        clk  => clk,
        tick => shared_tick
    );

    tx_inst : transmitter
        port map (
            clk      => clk,
            reset    => reset,
            tx_start => tx_start,
            datain   => x"AA",
            tx       => tx,
            tx_done  => tx_done,
            s_tick   => shared_tick
        );


    rx_inst : receiver
        port map (
            clk      => clk,
            reset    => reset,
            rx       => tx,   
            rx_done  => rx_done,
            dataout  => dataout,
            s_tick   => shared_tick
        );
    

    stim_proc: process
    begin
        wait for 100 ns;
        reset <= '0';

        wait for 200 ns;

        -- Send first byte
        tx_start <= '1';
        wait for clk_period;
        tx_start <= '0';
        
        wait until tx_done = '1';
        wait until rx_done = '1';

        -- Send second byte
        wait for 1000 ns;

        tx_start <= '1';
        wait for clk_period;
        tx_start <= '0';

        wait;

    end process;

end Behavioral;
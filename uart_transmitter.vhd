library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity transmitter is
    Port (
        clk      : in  STD_LOGIC;
        reset    : in  STD_LOGIC;
        tx_start : in  STD_LOGIC;
        datain   : in  STD_LOGIC_VECTOR(7 downto 0);
        tx       : out STD_LOGIC;
        tx_done  : out STD_LOGIC;
        s_tick : in STD_LOGIC
    );
end transmitter;

architecture Behavioral of transmitter is

    type state_type is (idle, start, data, stop);

    signal pstate, nstate : state_type;

    signal s_reg, s_next : unsigned(3 downto 0);
    signal n_reg, n_next : unsigned(2 downto 0);
    signal b_reg, b_next : std_logic_vector(7 downto 0);
    signal tx_reg, tx_next : std_logic;



begin
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                pstate <= idle;
                s_reg  <= (others => '0');
                n_reg  <= (others => '0');
                b_reg  <= (others => '0');
                tx_reg <= '1';
            else
                pstate <= nstate;
                s_reg  <= s_next;
                n_reg  <= n_next;
                b_reg  <= b_next;
                tx_reg <= tx_next;
            end if;
        end if;
    end process;

    
    process(pstate, s_reg, n_reg, b_reg, s_tick, tx_start, datain)
    begin
        nstate <= pstate;
        s_next <= s_reg;
        n_next <= n_reg;
        b_next <= b_reg;
        tx_next <= tx_reg;
        tx_done <= '0';

        case pstate is
            when idle =>
                tx_next <= '1';
                if tx_start = '1' then
                    nstate <= start;
                    b_next <= datain;
                    s_next <= (others => '0');
                end if;

            when start =>
                tx_next <= '0';
                if s_tick = '1' then
                    if s_reg = 15 then
                        nstate <= data;
                        s_next <= (others => '0');
                        n_next <= (others => '0');
                    else
                        s_next <= s_reg + 1;
                    end if;
                end if;

            when data =>
                tx_next <= b_reg(0);
                if s_tick = '1' then
                    if s_reg = 15 then
                        s_next <= (others => '0');
                        b_next <= '0' & b_reg(7 downto 1);

                        if n_reg = 7 then
                            nstate <= stop;
                        else
                            n_next <= n_reg + 1;
                        end if;
                    else
                        s_next <= s_reg + 1;
                    end if;
                end if;

            when stop =>
                tx_next <= '1';
                if s_tick = '1' then
                    if s_reg = 15 then
                        nstate <= idle;
                        tx_done <= '1';
                    else
                        s_next <= s_reg + 1;
                    end if;
                end if;
        end case;
    end process;

    tx <= tx_reg;

end Behavioral;
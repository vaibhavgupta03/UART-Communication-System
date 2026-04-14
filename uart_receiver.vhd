library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity receiver is
    Port ( 
        clk      : in  STD_LOGIC;
        reset    : in  STD_LOGIC;
        rx       : in  STD_LOGIC;
        rx_done  : out STD_LOGIC;
        dataout  : out STD_LOGIC_VECTOR(7 downto 0);
        s_tick   : in  STD_LOGIC
    );
end receiver;

architecture Behavioral of receiver is

    type state_type is (idle, start, data, stop);

    signal pstate, nstate : state_type;

    signal s_reg, s_next  : unsigned(3 downto 0);
    signal n_reg, n_next  : unsigned(2 downto 0);
    signal b_reg, b_next  : std_logic_vector(7 downto 0);

begin

    --------------------------------------------------------------------
    -- Sequential Process (Registers)
    --------------------------------------------------------------------
    process(clk, reset)
    begin
        if reset = '1' then
            pstate <= idle;
            s_reg  <= (others => '0');
            n_reg  <= (others => '0');
            b_reg  <= (others => '0');

        elsif rising_edge(clk) then
            pstate <= nstate;
            s_reg  <= s_next;
            n_reg  <= n_next;
            b_reg  <= b_next;
        end if;
    end process;

    --------------------------------------------------------------------
    -- Combinational Process (Next-State Logic)
    --------------------------------------------------------------------
    process(pstate, s_reg, n_reg, b_reg, s_tick, rx)
    begin
        -- Default assignments
        nstate   <= pstate;
        s_next   <= s_reg;
        n_next   <= n_reg;
        b_next   <= b_reg;
        rx_done  <= '0';

        case pstate is

            ----------------------------------------------------------------
            when idle =>
                if rx = '0' then  -- Start bit detected
                    nstate <= start;
                    s_next <= (others => '0');
                end if;

            ----------------------------------------------------------------
            when start =>
                if s_tick = '1' then
                    if s_reg = 7 then  -- Midpoint of start bit
                        nstate <= data;
                        s_next <= (others => '0');
                        n_next <= (others => '0');
                    else
                        s_next <= s_reg + 1;
                    end if;
                end if;

            ----------------------------------------------------------------
            when data =>
                if s_tick = '1' then
                    if s_reg = 15 then
                        s_next <= (others => '0');
                        b_next <= rx & b_reg(7 downto 1);

                        if n_reg = 7 then
                            nstate <= stop;
                        else
                            n_next <= n_reg + 1;
                        end if;
                    else
                        s_next <= s_reg + 1;
                    end if;
                end if;

            ----------------------------------------------------------------
            when stop =>
                if s_tick = '1' then
                    if s_reg = 15 then
                        nstate  <= idle;
                        rx_done <= '1';
                    else
                        s_next <= s_reg + 1;
                    end if;
                end if;

        end case;
    end process;

    --------------------------------------------------------------------
    -- Output Assignment
    --------------------------------------------------------------------
    dataout <= b_reg;

end Behavioral;
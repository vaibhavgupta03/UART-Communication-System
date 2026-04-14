library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity baudRateGenerator is
    Port ( clk : in  STD_LOGIC;
           tick : out  STD_LOGIC);
end baudRateGenerator;

architecture Behavioral of baudRateGenerator is
 signal count : unsigned(8 downto 0) := (others => '0');
 signal tick_out : STD_LOGIC := '0';
begin
 process(clk)
 begin
  if rising_edge(clk) then
   if(count = to_unsigned(326,9)) then
    count <= (others => '0');
    tick_out <= '1';
   else
    count <= count + 1;
    tick_out <= '0';
   end if;
  end if;
 end process;
 
 tick <= tick_out;  

end Behavioral;

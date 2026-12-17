library ieee;
use ieee.std_logic_1164.all;

entity dff is
    -- D FLIP-FLOP FOR THE PROGRAM COUNTER --
    generic (n: integer := 32); -- # OF BITS --
    port (clk, rst: in std_logic; -- CLOCK AND RESET SIGNALS --
    q: in std_logic_vector(n-1 downto 0); -- INPUT --
    d: out std_logic_vector(n-1 downto 0)); -- OUTPUT --
end entity dff;

architecture rtl of dff is
begin
    -- THE REGISTER IS A CLOCKED PROCESS --
    process(clk) begin
        if rising_edge(clk) then
            if rst = '1' then
                d <= (others => '0');
            else
                d <= q;
            end if;
        end if;
    end process;
end architecture;
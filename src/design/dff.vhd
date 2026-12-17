library ieee;
use ieee.std_logic_1164.all;

entity dff is
    generic (n: integer := 32);
    port (clk, rst: in std_logic;
    q: in std_logic_vector(n-1 downto 0);
    d: out std_logic_vector(n-1 downto 0));
end entity dff;

architecture rtl of dff is
begin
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
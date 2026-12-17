library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_mem is
    port(clk, MemWrite, MemRead: in std_logic;
    addr, data_wr: in std_logic_vector(31 downto 0);
    data_rd: out std_logic_vector(31 downto 0));
end entity;

architecture rtl of data_mem is
    type mem_arr is array(0 to 255) of std_logic_vector(31 downto 0);
    signal mem: mem_arr := (others => (others => '0'));
begin
    process(clk) begin
        if rising_edge(clk) then 
            if MemWrite = '1' then
                mem(to_integer(unsigned(addr(9 downto 2)))) <= data_wr;
            end if;
        end if;
    end process;

    data_rd <= mem(to_integer(unsigned(addr(9 downto 2)))) when MemRead = '1' else (others => '0');
end architecture;

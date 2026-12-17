library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity data_mem is
    -- DATA MEMORY: 256 CELLS OF 32-BIT WORDS = 1 KILOBYTE --
    port(clk, MemWrite, MemRead: in std_logic;
    addr, data_wr: in std_logic_vector(31 downto 0);
    data_rd: out std_logic_vector(31 downto 0));
end entity;

architecture rtl of data_mem is
    type mem_arr is array(0 to 255) of std_logic_vector(31 downto 0); -- MEMORY
    signal mem: mem_arr := (others => (others => '0')); -- MEMORY SIGNAL
begin
    -- DATA MEMORY IS A CLOCKED PROCESS --
    process(clk) begin
        if rising_edge(clk) then 
            if MemWrite = '1' then -- ONLY WRITE IF YOU CAN WRITE 
                mem(to_integer(unsigned(addr(9 downto 2)))) <= data_wr;
            end if;
        end if;
    end process;
    -- READ AT THE END --
    data_rd <= mem(to_integer(unsigned(addr(9 downto 2)))) when MemRead = '1' else (others => '0');
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.riscv_pkg.all; 

entity reg_file is
    -- REGISTER FILE: 32x32-BIT REGISTERS --
    port(addr_read1, addr_read2, addr_wr: in std_logic_vector(4 downto 0);
    clk, wr_en: in std_logic;
    wr_data: in std_logic_vector(31 downto 0);
    data_rd1, data_rd2: out std_logic_vector(31 downto 0));
end entity reg_file;

architecture rtl of reg_file is
    attribute ram_style : string;
    signal reg_arr: reg_arr_type := (others => (others => '0')); -- THE REGISTERS
    attribute ram_style of reg_arr : signal is "distributed"; -- MAP REGISTERS TO LUTRAM
begin
    -- REGISTER FILE IS CLOCKED --
    process(clk) begin
        if rising_edge(clk) then
            if wr_en = '1' and addr_wr /= "00000" then -- WRITE IF CAN WRITE AND IF REGISTER ISNT X0
                reg_arr(to_integer(unsigned(addr_wr))) <= wr_data; -- WRITE TO REGISTER
            end if;
        end if;
    end process;
    -- READ 2 REGISTERS AT THE SAME TIME --
    data_rd1 <= reg_arr(to_integer(unsigned(addr_read1)));
    data_rd2 <= reg_arr(to_integer(unsigned(addr_read2)));
end architecture;

library ieee;
use ieee.std_logic_1164.all;

package riscv_pkg is
    type reg_arr_type is array(0 to 31) of std_logic_vector(31 downto 0);
end package riscv_pkg;
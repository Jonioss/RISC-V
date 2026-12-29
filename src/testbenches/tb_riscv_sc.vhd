library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.riscv_pkg.all; 

entity tb_riscv_sc is
end entity;

architecture tb of tb_riscv_sc is

    -- RISC-V TOP --
    component top is
        -- TOP FUNCTION --
        generic(FILENAME: string := "v2_0_test.hex"); -- PROGRAM TO TEST
        port(clk, rst: in std_logic; -- CLOCK, RESET SIGNALS
--        pc_out, instr_out, alu_out: out std_logic_vector(31 downto 0); -- DEBUG OUTPUTS
--        ovf: out std_logic
        dbg: out std_logic); -- DEBUG OUTPUT OVERFLOW
    end component top;

    -- Signals --
    signal clk, rst, dbg: std_logic := '1';
--    signal ovf: std_logic;
--    signal pc_out, instr_out, alu_out: std_logic_vector(31 downto 0);

    -- Clock Period --
    constant CLK_PERIOD: time := 10 ns;

    constant EXPECTED: reg_arr_type := (
        3 => x"00000004", 
        5 => x"0000000C", 
        6 => x"00000003", 
        7 => x"00000001", 
        8 => x"FFFFFFFF", 
        10 => x"0000000C",
        16 => x"0000000D", 
        17 => x"0000000D", 
        18 => x"0000000D", 
        19 => x"0000000D",
        others => x"00000000"
    );

begin

    -- Unit Under Test --
--    UUT: top port map (clk=>clk, rst=>rst, pc_out=>pc_out, instr_out=>instr_out, alu_out=>alu_out, ovf=>ovf, dbg=>dbg); -- DEBUG
    UUT: top port map (clk=>clk, rst=>rst, dbg=>dbg); -- FREQUENCY ANALYSIS

    -- Clock Process --
    CLOCK_PROC:
    process
    begin
        clk <= not clk;
        wait for (CLK_PERIOD/2);
    end process;

    -- Stimulus --
    STIMULUS_PROC:
    process
        alias regfile is <<signal .tb_riscv_sc.UUT.REGU.reg_arr : reg_arr_type>>;
    begin
        rst <= '1';
        wait for (CLK_PERIOD/3);
        wait for (CLK_PERIOD);
        rst <= '0';
        wait for (80*CLK_PERIOD);
        -- Assertions --
        for i in 0 to 31 loop
            assert regfile(i) = EXPECTED(i)
                report "x" & integer'image(i) & " = " & to_hstring(regfile(i)) &
                       " | correct: " & to_hstring(EXPECTED(i));
        end loop;
        report "RUN OK!";
        std.env.stop;
        wait;
    end process;

end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_riscv_v1_3_sc is
end entity;

architecture tb of tb_riscv_v1_3_sc is

    -- RISC-V TOP --
    component top is
        -- TOP FUNCTION --
        generic(FILENAME: string := "programs/v1_3_test.hex"); -- PROGRAM TO TEST
        port(clk, rst: in std_logic; -- CLOCK, RESET SIGNALS
        pc_out, instr_out, alu_out: out std_logic_vector(31 downto 0); -- DEBUG OUTPUTS
        ovf: out std_logic); -- DEBUG OUTPUT OVERFLOW
    end component top;

    -- Signals --
    signal clk, rst: std_logic := '1';
    signal ovf: std_logic;
    signal pc_out, instr_out, alu_out: std_logic_vector(31 downto 0);

    type reg_arr_type is array(0 to 31) of std_logic_vector(31 downto 0);

    -- Clock Period --
    constant CLK_PERIOD: time := 10 ns;

begin

    -- Unit Under Test --
    UUT: top generic map (FILENAME => "programs/v1_3_test.hex")
             port map (clk=>clk, rst=>rst, pc_out=>pc_out, instr_out=>instr_out, alu_out=>alu_out, ovf=>ovf);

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
        alias regfile is <<signal .tb_riscv_v1_3_sc.UUT.REGU.reg_arr : reg_arr_type>>;
    begin
        rst <= '1';
        wait for (CLK_PERIOD/3);
        wait for (CLK_PERIOD);
        rst <= '0';
        wait for (25*CLK_PERIOD);
        assert pc_out = x"00000040" report ("pc = " & to_hstring(pc_out) & " | correct: 00000040");
        assert regfile(0) = x"00000000" report ("x0 = " & to_hstring(regfile(0)) & " | correct: 00000000");
        assert regfile(1) = x"00000000" report ("x1 = " & to_hstring(regfile(1)) & " | correct: 00000000"); -- auipc x1, 0     at 0x00
        assert regfile(2) = x"00001004" report ("x2 = " & to_hstring(regfile(2)) & " | correct: 00001004"); -- auipc x2, 1     at 0x04
        assert regfile(3) = x"FFFFFFFE" report ("x3 = " & to_hstring(regfile(3)) & " | correct: FFFFFFFE"); -- addi x3, x0, -2
        assert regfile(4) = x"FFFFFFFE" report ("x4 = " & to_hstring(regfile(4)) & " | correct: FFFFFFFE"); -- lb   (sign)
        assert regfile(5) = x"000000FE" report ("x5 = " & to_hstring(regfile(5)) & " | correct: 000000FE"); -- lbu  (zero)
        assert regfile(6) = x"FFFFFFFE" report ("x6 = " & to_hstring(regfile(6)) & " | correct: FFFFFFFE"); -- lh   (sign)
        assert regfile(7) = x"0000FFFE" report ("x7 = " & to_hstring(regfile(7)) & " | correct: 0000FFFE"); -- lhu  (zero)
        assert regfile(8) = x"FFFE00FE" report ("x8 = " & to_hstring(regfile(8)) & " | correct: FFFE00FE"); -- lw after sb + sh
        assert regfile(9) = x"00000001" report ("x9 = " & to_hstring(regfile(9)) & " | correct: 00000001"); -- addi x9, x0, 1
        assert regfile(10) = x"00000000" report ("x10 = " & to_hstring(regfile(10)) & " | correct: 00000000"); -- skipped: bltu taken
        assert regfile(11) = x"00000001" report ("x11 = " & to_hstring(regfile(11)) & " | correct: 00000001"); -- runs: bltu not taken
        assert regfile(12) = x"0000003C" report ("x12 = " & to_hstring(regfile(12)) & " | correct: 0000003C"); -- auipc x12, 0 at 0x3C
        std.env.stop;
        wait;
    end process;

end architecture;

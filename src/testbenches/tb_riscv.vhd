library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_riscv is
end entity;

architecture tb of tb_riscv is

    -- RISC-V TOP --
    component top is
        -- TOP FUNCTION --
        generic(FILENAME: string := "programs/alu_test.hex"); -- PROGRAM TO TEST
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
    UUT: top port map (clk=>clk, rst=>rst, pc_out=>pc_out, instr_out=>instr_out, alu_out=>alu_out, ovf=>ovf);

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
        alias regfile is <<signal .tb_riscv.UUT.REGU.reg_arr : reg_arr_type>>;
    begin
        rst <= '1';
        wait for (CLK_PERIOD/3);
        wait for (CLK_PERIOD);
        rst <= '0';
        wait for (25*CLK_PERIOD);
        -- Assertions --
        assert regfile(0) = x"00000000" report ("x0 = " & to_hstring(regfile(0)) & " | correct: 00000000");
        assert regfile(1) = x"FFFFFFF8" report ("x1 = " & to_hstring(regfile(1)) & " | correct: FFFFFFF8");
        assert regfile(2) = x"00000003" report ("x2 = " & to_hstring(regfile(2)) & " | correct: 00000003");
        assert regfile(3) = x"80000000" report ("x3 = " & to_hstring(regfile(3)) & " | correct: 80000000");
        assert regfile(4) = x"00000018" report ("x4 = " & to_hstring(regfile(4)) & " | correct: 00000018");
        assert regfile(5) = x"80000000" report ("x5 = " & to_hstring(regfile(5)) & " | correct: 80000000");
        assert regfile(6) = x"1FFFFFFF" report ("x6 = " & to_hstring(regfile(6)) & " | correct: 1FFFFFFF");
        assert regfile(7) = x"FFFFFFFF" report ("x7 = " & to_hstring(regfile(7)) & " | correct: FFFFFFFF");
        assert regfile(8) = x"00000001" report ("x8 = " & to_hstring(regfile(8)) & " | correct: 00000001");
        assert regfile(9) = x"F8000000" report ("x9 = " & to_hstring(regfile(9)) & " | correct: F8000000");
        assert regfile(10) = x"00000001" report ("x10 = " & to_hstring(regfile(10)) & " | correct: 00000001");
        assert regfile(11) = x"00000000" report ("x11 = " & to_hstring(regfile(11)) & " | correct: 00000000");
        assert regfile(12) = x"00000001" report ("x12 = " & to_hstring(regfile(12)) & " | correct: 00000001");
        assert regfile(13) = x"00000001" report ("x13 = " & to_hstring(regfile(13)) & " | correct: 00000001");
        assert regfile(14) = x"FFFFFFFB" report ("x14 = " & to_hstring(regfile(14)) & " | correct: FFFFFFFB");
        assert regfile(15) = x"00000007" report ("x15 = " & to_hstring(regfile(15)) & " | correct: 00000007");
        assert regfile(16) = x"FFFFFC00" report ("x16 = " & to_hstring(regfile(16)) & " | correct: FFFFFC00");
        assert regfile(17) = x"0000000B" report ("x17 = " & to_hstring(regfile(17)) & " | correct: 0000000B");
        assert regfile(18) = x"00000000" report ("x18 = " & to_hstring(regfile(18)) & " | correct: 00000000");
        assert regfile(19) = x"00000050" report ("x19 = " & to_hstring(regfile(19)) & " | correct: 00000050");
        assert regfile(20) = x"00000007" report ("x20 = " & to_hstring(regfile(20)) & " | correct: 00000007");
        assert regfile(21) = x"000000F0" report ("x21 = " & to_hstring(regfile(21)) & " | correct: 000000F0");
        assert regfile(22) = x"00000103" report ("x22 = " & to_hstring(regfile(22)) & " | correct: 00000103");
        assert regfile(23) = x"00000000" report ("x23 = " & to_hstring(regfile(23)) & " | correct: 00000000");
        assert regfile(24) = x"00000000" report ("x24 = " & to_hstring(regfile(24)) & " | correct: 00000000");
        assert regfile(25) = x"00000000" report ("x25 = " & to_hstring(regfile(25)) & " | correct: 00000000");
        assert regfile(26) = x"00000000" report ("x26 = " & to_hstring(regfile(26)) & " | correct: 00000000");
        assert regfile(27) = x"00000000" report ("x27 = " & to_hstring(regfile(27)) & " | correct: 00000000");
        assert regfile(28) = x"00000000" report ("x28 = " & to_hstring(regfile(28)) & " | correct: 00000000");
        assert regfile(29) = x"00000000" report ("x29 = " & to_hstring(regfile(29)) & " | correct: 00000000");
        assert regfile(30) = x"00000000" report ("x30 = " & to_hstring(regfile(30)) & " | correct: 00000000");
        assert regfile(31) = x"00000000" report ("x31 = " & to_hstring(regfile(31)) & " | correct: 00000000");
        report "RUN OK!";
        std.env.stop;
        wait;
    end process;

end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity tb_pc is
end entity tb_pc;

architecture tb of tb_pc is
    
    -- ADDER COMPONENT FOR PROGRAM COUNTER --
    component adder is
        -- ADDER: component to calculate next program counter
        port(pc, imm: in std_logic_vector(31 downto 0);
        ctrl_add: in std_logic;
        pc_next: out std_logic_vector(31 downto 0);
        ovf: out std_logic);
    end component adder;

    -- D FLIP-FLOP FOR THE PROGRAM COUNTER --
    component dff is
        generic (n: integer := 32); -- # OF BITS --
        port (clk, rst: in std_logic; -- CLOCK AND RESET SIGNALS --
        q: in std_logic_vector(n-1 downto 0); -- INPUT --
        d: out std_logic_vector(n-1 downto 0)); -- OUTPUT --
    end component dff;

    signal pc, imm: std_logic_vector(31 downto 0);
    signal ctrl_add, ovf: std_logic;
    signal clk: std_logic := '0';
    signal rst: std_logic;

    signal pc_inter: std_logic_vector(31 downto 0);

    constant CLK_PERIOD: TIME := 10 ns;

begin

    Clock:
    process
    begin
        clk <= not clk;
        wait for (CLK_PERIOD/2);
    end process;

    -- Unit Under Test --
    ADDU: adder port map (pc=>pc, imm=>imm, ctrl_add=>ctrl_add, pc_next=>pc_inter, ovf=>ovf);
    PCU: dff port map (q=>pc_inter, clk=>clk, rst=>rst, d=>pc);

    Stimulus:
    process
    begin
        -- Reset Program Counter --
        wait for CLK_PERIOD/4;
        rst <= '1';
        wait for 2*CLK_PERIOD;
        -- Start counting up --
        imm <= x"ffffffe3";
        ctrl_add <= '1';
        rst <= '0';
        wait for 4*CLK_PERIOD;
        -- Branch --
        ctrl_add <= '0';
        wait for CLK_PERIOD;
        -- Continue counting --
        ctrl_add <= '1';
        wait for 10*CLK_PERIOD;
        std.env.stop;
        wait;
    end process;

end architecture;
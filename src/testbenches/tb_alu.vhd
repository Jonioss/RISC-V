library ieee;
use ieee.std_logic_1164.all;

entity tb_alu is
end entity;

architecture tb of tb_alu is

    -- ALU COMPONENT --
    component alu is
        port(a, b: in std_logic_vector(31 downto 0);
        ALUOp: in std_logic_vector(3 downto 0);
        res: out std_logic_vector(31 downto 0);
        ovf, zero: out std_logic);
    end component alu;

    -- Signals --
    signal a, b, res, a_in, b_in, res_out: std_logic_vector(31 downto 0);
    signal op, op_in: std_logic_vector(3 downto 0);
    signal ovf, zero, ovf_out, zero_out: std_logic;

    -- Register --
    signal clk, rst: std_logic := '1';
    constant CLK_PERIOD: time := 10 ns;

begin

    -- ALU PART --
    UUT: alu port map (a=>a_in, b=>b_in, ALUOp=>op_in, res=>res_out, ovf=>ovf_out, zero=>zero_out);

    -- Clock process --
    CLOCK_PROC:
    process
    begin
        clk <= not clk;
        wait for (CLK_PERIOD/2);
    end process;

    -- Register process --
    REGISTER_PROC:
    process(clk, rst)
    begin
        if rst='1' then
            a_in <= (others=>'0');
            b_in <= (others=>'0');
            op_in <= (others=>'0');
            ovf <= '0';
            zero <= '1';
            res <= (others=>'0');
        elsif clk'event and clk='1' then
            a_in <= a;
            b_in <= b;
            op_in <= op;
            ovf <= ovf_out;
            zero <= zero_out;
            res <= res_out;
        end if;
    end process;

    -- Stimulus --
    STIMULUS_PROC:
    process
    begin
        wait for 2*CLK_PERIOD;
        wait for CLK_PERIOD/4;

        -- Stop reset and give inputs --
        rst <= '0';
        a <= x"12a4442d";
        b <= x"5421a001";

        -- ADD --
        op <= "0000";
        wait for 2*CLK_PERIOD;

        -- SUB --
        op <= "1000";
        wait for 2*CLK_PERIOD;

        -- SLL --
        op <= "0001";
        wait for 2*CLK_PERIOD;

        -- SLT --
        op <= "0010";
        wait for 2*CLK_PERIOD;

        -- SLTU --
        op <= "1010";
        wait for 2*CLK_PERIOD;

        -- XOR --
        op <= "0100";
        wait for 2*CLK_PERIOD;

        -- SRL --
        op <= "0101";
        wait for 2*CLK_PERIOD;

        -- SRA --
        op <= "1101";
        wait for 2*CLK_PERIOD;

        -- OR --
        op <= "0110";
        wait for 2*CLK_PERIOD;

        -- AND --
        op <= "0111";
        wait for 2*CLK_PERIOD;

        std.env.stop;
        wait;
    end process;

end architecture;

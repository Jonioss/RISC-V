library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_data_mem is
end entity;

architecture tb of tb_data_mem is

    -- DATA MEMORY COMPONENT --
    component data_mem is
        -- DATA MEMORY: 256 CELLS OF 32-BIT WORDS = 1 KILOBYTE --
        port(clk, MemWrite, MemRead: in std_logic;
        addr, data_wr: in std_logic_vector(31 downto 0);
        funct3: in std_logic_vector(2 downto 0);
        data_rd: out std_logic_vector(31 downto 0));
    end component data_mem;

    signal clk: std_logic := '1';
    signal funct3: std_logic_vector(2 downto 0) := "000";
    signal MemWrite, MemRead: std_logic;
    signal addr, data_wr, data_rd: std_logic_vector(31 downto 0);

    -- Clock Period --
    constant CLK_PERIOD: time := 10 ns;

begin

    -- Unit Under Test --
    UUT: data_mem port map (clk=>clk, MemWrite=>MemWrite, MemRead=>MemRead, addr=>addr, data_wr=>data_wr, data_rd=>data_rd, funct3=>funct3);

    -- Clock Process --
    CLOCK_PROC:
    process
    begin
        clk <= not clk;
        wait for (CLK_PERIOD/2);
    end process;

    -- Stimulus --
    STIMULUS:
    process
    begin
        -- do not change values at posedge clock --
        MemWrite <= '0';
        MemRead <= '0';
        addr <= (others=>'0');
        data_wr <= (others=>'0');
        wait for (CLK_PERIOD/4);

        -- write something to cell 52 --
        MemWrite <= '1';
        addr <= std_logic_vector(to_unsigned(4*52, 32));
        data_wr <= x"22255aaf";
        wait for 2*CLK_PERIOD;

        -- stop writing --
        MemWrite <= '0';
        data_wr <= x"87ffad21";
        wait for 2*CLK_PERIOD;

        -- read what we wrote to cell 52 --
        MemRead <= '1';
        wait for 2*CLK_PERIOD;

        -- write to cell 89 --
        MemWrite <= '1';
        MemRead <= '0';
        addr <= std_logic_vector(to_unsigned(4*89, 32));
        wait for 2*CLK_PERIOD;

        -- read what we wrote to cell 89 --
        MemWrite <= '0';
        MemRead <= '1';
        wait for 2*CLK_PERIOD;

         -- sw 11223344 to cell 0 --
        MemWrite <= '1';
        MemRead <= '0';
        funct3 <= "010";
        addr <= std_logic_vector(to_unsigned(0, 32));
        data_wr <= x"11223344";
        wait for 2*CLK_PERIOD;

        -- sb to address 1 --
        funct3 <= "000";
        addr <= std_logic_vector(to_unsigned(1, 32));
        data_wr <= x"123456aa";
        wait for 2*CLK_PERIOD;

        -- read cell 0: 1122aa44 --
        MemWrite <= '0';
        MemRead <= '1';
        funct3 <= "010";
        addr <= std_logic_vector(to_unsigned(0, 32));
        wait for 2*CLK_PERIOD;

        -- sh to address 2 --
        MemWrite <= '1';
        MemRead <= '0';
        funct3 <= "001";
        addr <= std_logic_vector(to_unsigned(2, 32));
        data_wr <= x"0000bbcc";
        wait for 2*CLK_PERIOD;

        -- sb to address 3 --
        funct3 <= "000";
        addr <= std_logic_vector(to_unsigned(3, 32));
        data_wr <= x"000000ee";
        wait for 2*CLK_PERIOD;

        -- read cell 0: eeccaa44 --
        MemWrite <= '0';
        MemRead <= '1';
        funct3 <= "010";
        addr <= std_logic_vector(to_unsigned(0, 32));
        wait for 2*CLK_PERIOD;

        -- lb address 1: ffffffaa --
        funct3 <= "000";
        addr <= std_logic_vector(to_unsigned(1, 32));
        wait for 2*CLK_PERIOD;

        -- lbu address 1: 000000aa --
        funct3 <= "100";
        wait for 2*CLK_PERIOD;

        -- lh address 2: ffffeecc --
        funct3 <= "001";
        addr <= std_logic_vector(to_unsigned(2, 32));
        wait for 2*CLK_PERIOD;

        -- lhu address 2: 0000eecc --
        funct3 <= "101";
        wait for 2*CLK_PERIOD;

        -- stop --
        std.env.stop;
        wait;
    end process;

end architecture;
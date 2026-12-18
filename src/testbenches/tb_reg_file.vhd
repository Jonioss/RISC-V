library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_reg_file is
end entity;

architecture tb of tb_reg_file is

    -- REGISTER FILE COMPONENT --
    component reg_file is
        -- REGISTER FILE: 32x32-BIT REGISTERS --
        port(addr_read1, addr_read2, addr_wr: in std_logic_vector(4 downto 0);
        clk, wr_en: in std_logic;
        wr_data: in std_logic_vector(31 downto 0);
        data_rd1, data_rd2: out std_logic_vector(31 downto 0));
    end component reg_file;

    signal addr_read1, addr_read2, addr_wr: std_logic_vector(4 downto 0);
    signal clk: std_logic := '1';
    signal wr_en: std_logic;
    signal wr_data, data_rd1, data_rd2: std_logic_vector(31 downto 0);

    constant CLK_PERIOD: time := 10 ns;

begin

    -- Unit Under Test --
    UUT: reg_file port map (addr_read1=>addr_read1, addr_read2=>addr_read2, addr_wr=>addr_wr,
        clk=>clk, wr_en=>wr_en,
        wr_data=>wr_data,
        data_rd1=>data_rd1, data_rd2=>data_rd2);
    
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
    begin
        addr_read1 <= (others=>'0');
        addr_read2 <= (others=>'0');
        addr_wr <= (others=>'0');
        wr_en <= '0';
        wr_data <= (others=>'0');
        -- dont change inputs on posedge clock --
        wait for (CLK_PERIOD/3);

        -- write to 3 of the registers --
        wr_en <= '1';
        -- #1
        wr_data <= x"4419fda8";
        addr_wr <= std_logic_vector(to_unsigned(18, 5));
        wait for (2*CLK_PERIOD);
        -- #2
        wr_data <= x"002f8abb";
        addr_wr <= std_logic_vector(to_unsigned(2, 5));
        wait for (2*CLK_PERIOD);
        -- #3
        wr_data <= x"01101123";
        addr_wr <= std_logic_vector(to_unsigned(7, 5));
        wait for (2*CLK_PERIOD);

        -- read x0, x18, x2, x7 --
        wr_en <= '0';
        addr_read1 <= std_logic_vector(to_unsigned(0, 5));
        addr_read2 <= std_logic_vector(to_unsigned(18, 5));
        wait for (2*CLK_PERIOD);
        addr_read1 <= std_logic_vector(to_unsigned(2, 5));
        addr_read2 <= std_logic_vector(to_unsigned(7, 5));
        wait for (2*CLK_PERIOD);

        -- attempt to write to x0 --
        wr_en <= '1';
        addr_wr <= "00000";
        wr_data <= (others=>'1');
        wait for (2*CLK_PERIOD);

        -- end --
        std.env.stop;
        wait;
    end process;

end architecture;

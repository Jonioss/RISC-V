library ieee;
use ieee.std_logic_1164.all;

entity tb_barrelshifter is
end entity tb_barrelshifter;

architecture tb of tb_barrelshifter is

    -- Barrelshifter Component --
    component barrelshifter is
        port(a: in std_logic_vector(31 downto 0);
            b: in std_logic_vector(4 downto 0);
            c: in std_logic_vector(1 downto 0);
            outp: out std_logic_vector(31 downto 0));
    end component barrelshifter;

    -- UUT Signals --
    signal a: std_logic_vector(31 downto 0);
    signal b: std_logic_vector(4 downto 0);
    signal c: std_logic_vector(1 downto 0);
    signal outp: std_logic_vector(31 downto 0);

begin

    -- UUT --
    UUT: barrelshifter port map (a=>a, b=>b, c=>c, outp=>outp);

    -- Stimulus --
    Stimulus:
    process
    begin
        -- vivado does this on timing simulation --
        wait for 100 ns;

        a <= x"abb4120b";
        b <= "00011";
        c <= "00";
        wait for 10 ns;
        
        b <= "10010";
        wait for 10 ns;

        c <= "01";
        b <= "11001";
        wait for 10 ns;

        b <= "10001";
        wait for 10 ns;

        c <= "11";
        b <= "01111";
        wait for 10 ns;

        b <= "00001";
        wait for 10 ns;

        std.env.stop;
        wait;
    end process;

end architecture tb;

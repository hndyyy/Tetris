library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Tetris_top is
    Port (
        clk   : in  STD_LOGIC;
        btnU  : in  STD_LOGIC;
        btnD  : in  STD_LOGIC;
        btnL  : in  STD_LOGIC;
        btnR  : in  STD_LOGIC;
        btnC  : in  STD_LOGIC;
        HSync : out STD_LOGIC;
        VSync : out STD_LOGIC;
        R     : out STD_LOGIC_VECTOR(2 downto 0);
        G     : out STD_LOGIC_VECTOR(2 downto 0);
        B     : out STD_LOGIC_VECTOR(1 downto 0);
        Seg   : out STD_LOGIC_VECTOR(7 downto 0);
        An    : out STD_LOGIC_VECTOR(3 downto 0);
        t     : out STD_LOGIC
    );
end Tetris_top;

architecture Behavioral of Tetris_top is

    signal gridA       : STD_LOGIC_VECTOR(199 downto 0);
    signal gridB       : STD_LOGIC_VECTOR(199 downto 0);
    signal score       : STD_LOGIC_VECTOR(12 downto 0);

    signal pulse_spin  : STD_LOGIC;
    signal pulse_down  : STD_LOGIC;
    signal pulse_left  : STD_LOGIC;
    signal pulse_right : STD_LOGIC;
    signal pulse_reset : STD_LOGIC;

    component button_input is
        Port (
            clk         : in  STD_LOGIC;
            btnU        : in  STD_LOGIC;
            btnD        : in  STD_LOGIC;
            btnL        : in  STD_LOGIC;
            btnR        : in  STD_LOGIC;
            btnC        : in  STD_LOGIC;
            pulse_spin  : out STD_LOGIC;
            pulse_down  : out STD_LOGIC;
            pulse_left  : out STD_LOGIC;
            pulse_right : out STD_LOGIC;
            pulse_reset : out STD_LOGIC
        );
    end component;

    component tetris_main is
        Port (
            clk       : in  STD_LOGIC;
            Btn_Left  : in  STD_LOGIC;
            Btn_Right : in  STD_LOGIC;
            Btn_Down  : in  STD_LOGIC;
            Btn_Spin  : in  STD_LOGIC;
            Btn_Rst   : in  STD_LOGIC;
            Btn_Pause : in  STD_LOGIC;
            GridS     : out STD_LOGIC_VECTOR(199 downto 0);
            GridA     : out STD_LOGIC_VECTOR(199 downto 0);
            Score     : out STD_LOGIC_VECTOR(12 downto 0)
        );
    end component;

    component tetris_vga2 is
        Port (
            clk   : in  STD_LOGIC;
            GridA : in  STD_LOGIC_VECTOR(199 downto 0);
            GridB : in  STD_LOGIC_VECTOR(199 downto 0);
            HSync : out STD_LOGIC;
            VSync : out STD_LOGIC;
            R     : out STD_LOGIC_VECTOR(2 downto 0);
            G     : out STD_LOGIC_VECTOR(2 downto 0);
            B     : out STD_LOGIC_VECTOR(1 downto 0)
        );
    end component;

    component tetris_seg is
        Port (
            clk : in  STD_LOGIC;
            num : in  STD_LOGIC_VECTOR(12 downto 0);
            seg : out STD_LOGIC_VECTOR(7 downto 0);
            an  : out STD_LOGIC_VECTOR(3 downto 0)
        );
    end component;

begin

    t <= '0';

    -- Button input controller for Basys 3 push buttons (Up, Down, Left, Right, Center)
    btn_ctrl : button_input
        port map (
            clk         => clk,
            btnU        => btnU,
            btnD        => btnD,
            btnL        => btnL,
            btnR        => btnR,
            btnC        => btnC,
            pulse_spin  => pulse_spin,
            pulse_down  => pulse_down,
            pulse_left  => pulse_left,
            pulse_right => pulse_right,
            pulse_reset => pulse_reset
        );

    -- Core Tetris game logic
    M_TET : tetris_main
        port map (
            clk       => clk,
            Btn_Left  => pulse_left,
            Btn_Right => pulse_right,
            Btn_Down  => pulse_down,
            Btn_Spin  => pulse_spin,
            Btn_Rst   => pulse_reset,
            Btn_Pause => '0',
            GridS     => gridA,
            GridA     => gridB,
            Score     => score
        );

    -- VGA display controller
    M_VGA : tetris_vga2
        port map (
            clk   => clk,
            GridA => gridA,
            GridB => gridB,
            HSync => HSync,
            VSync => VSync,
            R     => R,
            G     => G,
            B     => B
        );

    -- Seven-segment display controller for score
    M_SEG : tetris_seg
        port map (
            clk => clk,
            num => score,
            seg => Seg,
            an  => An
        );

end Behavioral;

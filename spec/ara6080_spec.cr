require "./spec_helper"

describe Ara6080 do
  it "calculates the deterministic demo" do
    r = Ara6080.demo
    r[0].should be_close(1750.0, 0.01)
    r[1].should be_close(1040.0, 0.01)
    r[2].should be_close(710.0, 0.01)
    r[3].should be_close(22.19, 0.01)
  end

  it "matches a hand-checked case" do
    # left after fixed 1000-400=600; variable 100*4=400; month end 200; 200/1000*100=20
    r = Ara6080.calculate(1000.0, 400.0, 100.0, 4.0, 1)
    r[0].should be_close(600.0, 0.01)
    r[1].should be_close(400.0, 0.01)
    r[2].should be_close(200.0, 0.01)
    r[3].should be_close(20.0, 0.01)
  end

  it "is educational: does not guarantee a job or income, local export/import" do
    page = Ara6080::PAGE
    page.should contain("does not guarantee a job or income")
    page.should contain("Não garante emprego nem renda")
    page.should contain("No garantiza empleo ni ingresos")
    page.should contain(%(id="expbtn"))
    page.should contain(%(id="impfile"))
    File.read("README.md").should contain("does not guarantee a job or income")
    File.read("README.pt-BR.md").should contain("Não garante emprego nem renda")
    File.read("README.es.md").should contain("No garantiza empleo ni ingresos")
  end

  it "applies the spending factor to the month end" do
    # variant 3 factor 1.45: month end 1000 - 400 - 100*1.45*4 = 20
    Ara6080.calculate(1000.0, 400.0, 100.0, 4.0, 3)[2].should be_close(20.0, 0.01)
  end

  it "rejects negative inputs and bad variants" do
    expect_raises(ArgumentError) { Ara6080.calculate(-1.0, 1.0, 1.0, 1.0) }
    expect_raises(ArgumentError) { Ara6080.calculate(1.0, 1.0, 1.0, 1.0, 9) }
  end

  it "serves a trilingual page (EN default, PT, ES) with a saved preference" do
    page = Ara6080::PAGE
    page.should contain(%("en"))
    page.should contain(%("pt"))
    page.should contain(%("es"))
    page.should contain("localStorage")
    page.should contain(%(data-lang="pt"))
    page.should contain(%(data-lang="es"))
    page.should contain(Ara6080::NAME_PT)
    page.should contain(Ara6080::NAME_ES)
  end

  it "ships three linked READMEs" do
    File.read("README.md").should contain("README.pt-BR.md")
    File.read("README.md").should contain("README.es.md")
    File.exists?("README.pt-BR.md").should be_true
    File.exists?("README.es.md").should be_true
  end

  it "is an accessibility example: skip link, visible focus, aria-live, reduced motion, alt text" do
    page = Ara6080::PAGE
    page.should contain(%(class="skip"))
    page.should contain(":focus-visible")
    page.should contain(%(aria-live="polite"))
    page.should contain("prefers-reduced-motion")
    page.should contain(%(role="img"))
    File.read("README.md").should contain("![demo](assets/demo.gif)")
    File.read("README.md").should contain(%(alt="))
  end

  it "renders a deterministic chart" do
    Ara6080.grafico_svg.should eq(Ara6080.grafico_svg)
    Ara6080.grafico_svg.should contain("<svg")
  end
end

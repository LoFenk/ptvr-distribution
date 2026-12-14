// Offline check of the generated file and every relative download link.
const {chromium}=require("playwright-core")
const path=require("node:path")
const fs=require("node:fs")
const {pathToFileURL,fileURLToPath}=require("node:url")
const assert=require("node:assert/strict")
;(async()=>{
    const site=path.resolve(__dirname,"../dist/index.html")
    const browser=await chromium.launch({executablePath:process.env.CHROME_PATH,headless:true})
    try {
        const page=await browser.newPage({offline:true})
        const remote=[]
        page.on("request", req=>{ if(!req.url().startsWith("file:")) remote.push(req.url()) })
        await page.goto(pathToFileURL(site).href)
        assert((await page.title()).startsWith("Pepper Tube VR"))
        assert.equal(await page.locator("header strong").textContent(),"Pepper Tube VR")
        assert.equal(await page.locator("a.download").count(),4)
        for (const file of await page.locator("a.download").evaluateAll(links => links.map(a => a.getAttribute("href")))) {
            assert(file.startsWith("PepperTubeVR-"))
        }
        for(const href of await page.locator("a").evaluateAll(a=>a.map(e=>e.href))){
            const dest=fileURLToPath(href)
            assert.equal(path.dirname(dest),path.dirname(site))
            assert(fs.statSync(dest).isFile())
        }
        for(const width of [320,375,700,740,1024,1440]){
            await page.setViewportSize({width,height:1500})
            assert(await page.evaluate(()=>document.body.scrollWidth<=innerWidth))
            if(process.env.PTVR_TEST_OUTPUT && [375,1024].includes(width)){
                await page.screenshot({path:path.join(process.env.PTVR_TEST_OUTPUT,"downloads-"+width+".png"),fullPage:true})
            }
        }
        assert.deepEqual(remote,[])
        console.log("PASS offline site, links, four packages and widths 320–1440")
    } finally {
        await browser.close()
    }
})().catch(err=>{console.error(err);process.exitCode=1})

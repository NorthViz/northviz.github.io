---
layout: default
---

<div class="hero"><img class="avatar" src="https://avatars.githubusercontent.com/u/83808208?v=4" alt="NorthViz avatar"><p class="eyebrow">R · GIS · Ecological data</p><h1>Figures that <span class="accentWord">answer</span> first.</h1><p class="lead">NorthViz is a notebook on R data visualization and GIS: turning ecological and environmental data into figures that are readable, reproducible, and ready to publish.</p><div class="chips"><span class="chip">ggplot2</span><span class="chip">spatial maps</span><span class="chip">community ecology</span><span class="chip">causal diagrams</span><span class="chip">reproducible workflows</span></div><div class="actions"><a class="btn" href="#posts">Read the posts</a><a class="btn ghost" href="https://github.com/NorthViz/forecastR_map">forecastR_map project</a></div><div class="term"><span class="prompt">&gt;</span> library(ggplot2)<br><span class="prompt">&gt;</span> plotData <span class="amber">%&gt;%</span> ggplot(aes(x = elevation, y = cover)) +<br>&nbsp;&nbsp;&nbsp;&nbsp;geom_point() + labs(title = <span class="amber">"Cover falls with elevation"</span>)</div></div>

<section id="posts"><h2>Latest posts</h2>
{% for post in site.posts %}{% unless post.tags contains "reading notes" %}<a class="card" href="{{ post.url }}"><h3>{{ post.title }}</h3><p>{{ post.description }}</p><p class="meta"><time>{{ post.date | date: "%Y-%m-%d" }}</time>{% for tag in post.tags %}<span class="tag">{{ tag }}</span>{% endfor %}</p></a>{% endunless %}{% endfor %}
</section>

<section id="reading-notes"><h2>Reading notes</h2><p class="series-intro">A four-part series organised by theme, drawn from notes on Hands-On Programming with R, Advanced R, R for Data Science, R for the Rest of Us, and the Google and tidyverse style guides.</p>
{% assign notes = site.posts | where_exp: "post", "post.tags contains 'reading notes'" | sort: "title" %}{% for post in notes %}<a class="card" href="{{ post.url }}"><h3>{{ post.title }}</h3><p>{{ post.description }}</p><p class="meta"><time>{{ post.date | date: "%Y-%m-%d" }}</time></p></a>{% endfor %}
</section>

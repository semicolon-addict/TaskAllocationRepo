import { storyCatalog } from "../../stories/catalog";

export default function StoriesPage() {
  return (
    <main className="page">
      <header className="page-header">
        <div>
          <h1>ClosureOS component stories</h1>
          <p>Static Storybook-compatible fixture harness. It does not require a live backend.</p>
        </div>
      </header>
      <section className="grid">
        {storyCatalog.map((story) => (
          <article className="panel" key={story.name}>
            <h2>{story.name}</h2>
            <p>{story.states.join(" · ")}</p>
            {story.render}
          </article>
        ))}
      </section>
    </main>
  );
}

import { projectSummary } from "@/lib/mockProject";
import styles from "./StatusBar.module.css";

export function StatusBar() {
  const { fileCount, directoryCount, routeCount, framework, language, repository } =
    projectSummary;

  return (
    <footer className={styles.bar}>
      <span>
        {fileCount + directoryCount} items ({fileCount} files, {directoryCount} folders)
      </span>
      <span className={styles.sep}>·</span>
      <span>{routeCount} routes</span>
      <span className={styles.sep}>·</span>
      <span>{framework}</span>
      <span className={styles.sep}>·</span>
      <span>{language}</span>
      <span className={styles.sep}>·</span>
      <span>{repository} repository</span>
      <span className={styles.principle}>Show what you know. Never disguise inference as fact.</span>
    </footer>
  );
}

export class Utils {
  /**
   * Utility will format a full date object to desired string format
   *
   * @param dateObj - The date object to format
   * @returns - formatted date string form MM/DD/YYYY - HH:MM:SS AM/PM
   */
  static formatFullTimestamp(dateObj) {
    const date = dateObj instanceof Date ? dateObj : new Date(dateObj);
    const mm = String(date.getMonth() + 1).padStart(2, "0");
    const dd = String(date.getDate()).padStart(2, "0");
    const yyyy = date.getFullYear();
    let hours = date.getHours();
    const minutes = String(date.getMinutes()).padStart(2, "0");
    const seconds = String(date.getSeconds()).padStart(2, "0");
    const ampm = hours >= 12 ? "PM" : "AM";
    hours = hours % 12;
    hours = hours ? hours : 12;
    const strTime = `${hours}:${minutes}:${seconds} ${ampm}`;
    return `${mm}/${dd}/${yyyy} - ${strTime}`;
  }
}
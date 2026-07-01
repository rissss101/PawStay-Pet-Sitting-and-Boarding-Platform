package controller;

import dao.BookingDAO;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;
import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

@WebListener
public class BackgroundJobManager implements ServletContextListener {

    private ScheduledExecutorService scheduler;

    @Override
    public void contextInitialized(ServletContextEvent event) {
        // Create a thread pool for background tasks
        scheduler = Executors.newSingleThreadScheduledExecutor();

        // Define the task to run
        Runnable autoCleanTask = new Runnable() {
            @Override
            public void run() { // <-- This is the line that was missing!
                try {
                    BookingDAO bookingDAO = new BookingDAO();
                    
                    // 1. Cancel Unpaid Bookings 
                    bookingDAO.cancelUnpaidBookings();
                    
                    // 2. Expire ignored pending requests 
                    bookingDAO.expireOldPendingBookings();
                    
                    // 3. THE NEW SYSTEM: Process Dynamic Reminders & Escalations
                    bookingDAO.processDynamicHandshakeReminders();
                    
                } catch (Exception e) {
                    System.err.println("Background Scheduler Encountered an Error:");
                    e.printStackTrace();
                }
            }
        };

        // TEMPORARY FOR TESTING: Runs every 1 minute
        scheduler.scheduleAtFixedRate(autoCleanTask, 1, 30, TimeUnit.MINUTES);
        System.out.println("PawStay Background Job Manager Initialized: Scanning every 1 minute.");
    }

    @Override
    public void contextDestroyed(ServletContextEvent event) {
        // Safely shut down the thread pool when the server stops
        if (scheduler != null) {
            scheduler.shutdownNow();
            System.out.println("PawStay Background Job Manager Destroyed.");
        }
    }
}